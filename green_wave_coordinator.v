`timescale 1ns/1ps
module green_wave_coordinator #(
    parameter integer DELAY_CYCLES = 5,
    parameter integer COUNTER_WIDTH = 16
)(
    input  wire clk,
    input  wire rst_n,
    input  wire master_ns_start,
    input  wire enable,
    output reg  slave_ns_start
);
    reg [COUNTER_WIDTH-1:0] delay_count;
    reg pending;

    always @(posedge clk) begin
        if (!rst_n) begin
            delay_count    <= {COUNTER_WIDTH{1'b0}};
            pending        <= 1'b0;
            slave_ns_start <= 1'b0;
        end else begin
            slave_ns_start <= 1'b0;
            if (!enable) begin
                delay_count <= {COUNTER_WIDTH{1'b0}};
                pending     <= 1'b0;
            end else if (master_ns_start && !pending) begin
                if (DELAY_CYCLES == 0) begin
                    slave_ns_start <= 1'b1;
                end else begin
                    delay_count <= {{(COUNTER_WIDTH-1){1'b0}},1'b1};
                    pending <= 1'b1;
                end
            end else if (pending) begin
                if (delay_count >= DELAY_CYCLES) begin
                    slave_ns_start <= 1'b1;
                    delay_count <= {COUNTER_WIDTH{1'b0}};
                    pending <= 1'b0;
                end else begin
                    delay_count <= delay_count + 1'b1;
                end
            end
        end
    end
endmodule
