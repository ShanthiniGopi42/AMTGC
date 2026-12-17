`timescale 1ns/1ps
module junction_controller #(
    parameter integer COUNTER_WIDTH = 16,
    parameter integer GREEN_TIME = 12,
    parameter integer YELLOW_TIME = 3,
    parameter integer RED_TIME = 2,
    parameter integer PED_TIME = 4,
    parameter integer MIN_GREEN_TIME = 8,
    parameter integer MAX_GREEN_TIME = 24,
    parameter integer DENSITY_STEP = 2,
    parameter integer IS_MASTER = 1
)(
    input  wire clk,
    input  wire rst_n,
    input  wire emergency_override,
    input  wire ns_start_enable,
    input  wire [2:0] traffic_density,
    input  wire ped_button,
    input  wire ped_grant,
    output wire ped_request,
    output reg  ns_green,
    output reg  ns_yellow,
    output reg  ns_red,
    output reg  ew_green,
    output reg  ew_yellow,
    output reg  ew_red,
    output reg  ns_start_pulse,
    output reg [3:0] state_debug
);
    localparam [3:0] ST_IDLE      = 4'd0;
    localparam [3:0] ST_NS_GREEN  = 4'd1;
    localparam [3:0] ST_NS_YELLOW= 4'd2;
    localparam [3:0] ST_ALL_RED_1 = 4'd3;
    localparam [3:0] ST_PED       = 4'd4;
    localparam [3:0] ST_EW_GREEN  = 4'd5;
    localparam [3:0] ST_EW_YELLOW = 4'd6;
    localparam [3:0] ST_ALL_RED_2 = 4'd7;
    localparam [3:0] ST_EMERGENCY = 4'd8;

    reg [3:0] state;
    reg ped_pending;
    reg ped_authorized;
    reg [3:0] ped_return_state;
    reg [COUNTER_WIDTH-1:0] green_target_reg;
    reg [COUNTER_WIDTH-1:0] timer_target;
    wire timer_done;
    wire timer_start;

    wire [COUNTER_WIDTH-1:0] density_extension =
        traffic_density * DENSITY_STEP;
    wire [COUNTER_WIDTH-1:0] calculated_green =
        GREEN_TIME + density_extension;
    wire [COUNTER_WIDTH-1:0] bounded_green =
        (calculated_green < MIN_GREEN_TIME) ? MIN_GREEN_TIME :
        (calculated_green > MAX_GREEN_TIME) ? MAX_GREEN_TIME :
        calculated_green;

    assign timer_start = (state == ST_NS_GREEN) ||
                         (state == ST_NS_YELLOW) ||
                         (state == ST_ALL_RED_1) ||
                         (state == ST_PED) ||
                         (state == ST_EW_GREEN) ||
                         (state == ST_EW_YELLOW) ||
                         (state == ST_ALL_RED_2);

    assign ped_request = ped_pending;

    generic_timer #(.COUNTER_WIDTH(COUNTER_WIDTH)) phase_timer (
        .clk(clk),
        .rst_n(rst_n),
        .start(timer_start),
        .count_target(timer_target),
        .done(timer_done)
    );

    always @(*) begin
        timer_target = green_target_reg;
        case (state)
            ST_NS_GREEN, ST_EW_GREEN: timer_target = green_target_reg;
            ST_NS_YELLOW, ST_EW_YELLOW: timer_target = YELLOW_TIME;
            ST_ALL_RED_1, ST_ALL_RED_2: timer_target = RED_TIME;
            ST_PED: timer_target = PED_TIME;
            default: timer_target = {COUNTER_WIDTH{1'b0}};
        endcase
    end

    always @(*) begin
        ns_green = 1'b0; ns_yellow = 1'b0; ns_red = 1'b1;
        ew_green = 1'b0; ew_yellow = 1'b0; ew_red = 1'b1;
        state_debug = state;
        case (state)
            ST_NS_GREEN: begin ns_green=1'b1; ns_red=1'b0; end
            ST_NS_YELLOW: begin ns_yellow=1'b1; ns_red=1'b0; end
            ST_EW_GREEN: begin ew_green=1'b1; ew_red=1'b0; end
            ST_EW_YELLOW: begin ew_yellow=1'b1; ew_red=1'b0; end
            default: begin
                ns_green=1'b0; ns_yellow=1'b0; ns_red=1'b1;
                ew_green=1'b0; ew_yellow=1'b0; ew_red=1'b1;
            end
        endcase
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            ped_pending <= 1'b0;
            ped_authorized <= 1'b0;
            ped_return_state <= ST_EW_GREEN;
            green_target_reg <= GREEN_TIME;
            ns_start_pulse <= 1'b0;
        end else begin
            ns_start_pulse <= 1'b0;

            if (ped_button)
                ped_pending <= 1'b1;
            if (ped_grant) begin
                ped_pending <= 1'b0;
                ped_authorized <= 1'b1;
            end

            if (emergency_override) begin
                state <= ST_EMERGENCY;
            end else begin
                case (state)
                    ST_IDLE: begin
                        if ((IS_MASTER != 0) || ns_start_enable) begin
                            state <= ST_NS_GREEN;
                            green_target_reg <= bounded_green;
                            if (IS_MASTER != 0) ns_start_pulse <= 1'b1;
                        end
                    end
                    ST_NS_GREEN: begin
                        if (timer_done) state <= ST_NS_YELLOW;
                    end
                    ST_NS_YELLOW: begin
                        if (timer_done) state <= ST_ALL_RED_1;
                    end
                    ST_ALL_RED_1: begin
                        if (timer_done) begin
                            if (ped_authorized) begin
                                state <= ST_PED;
                                ped_return_state <= ST_EW_GREEN;
                            end else state <= ST_EW_GREEN;
                            green_target_reg <= bounded_green;
                        end
                    end
                    ST_PED: begin
                        if (timer_done) begin
                            state <= ped_return_state;
                            ped_authorized <= 1'b0;
                            if (ped_return_state == ST_NS_GREEN)
                                ns_start_pulse <= 1'b1;
                            green_target_reg <= bounded_green;
                        end
                    end
                    ST_EW_GREEN: begin
                        if (timer_done) state <= ST_EW_YELLOW;
                    end
                    ST_EW_YELLOW: begin
                        if (timer_done) state <= ST_ALL_RED_2;
                    end
                    ST_ALL_RED_2: begin
                        if (timer_done) begin
                            if (ped_authorized) begin
                                state <= ST_PED;
                                ped_return_state <= (IS_MASTER != 0) ? ST_NS_GREEN : ST_IDLE;
                            end else if (IS_MASTER != 0) begin
                                state <= ST_NS_GREEN;
                                green_target_reg <= bounded_green;
                                ns_start_pulse <= 1'b1;
                            end else begin
                                state <= ST_IDLE;
                            end
                        end
                    end
                    ST_EMERGENCY: begin
                        if (!emergency_override) begin
                            if (IS_MASTER != 0) begin
                                state <= ST_NS_GREEN;
                                green_target_reg <= bounded_green;
                                ns_start_pulse <= 1'b1;
                            end else state <= ST_IDLE;
                        end
                    end
                    default: begin
                        state <= (IS_MASTER != 0) ? ST_NS_GREEN : ST_IDLE;
                    end
                endcase
            end
        end
    end
endmodule
