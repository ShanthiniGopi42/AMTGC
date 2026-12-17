`timescale 1ns/1ps
module amtgc_top #(
    parameter integer GREEN_WAVE_DELAY = 5,
    parameter integer COUNTER_WIDTH = 16
)(
    input wire clk,
    input wire rst_n,
    input wire emergency_override,
    input wire [2:0] traffic_density_a,
    input wire [2:0] traffic_density_b,
    input wire ped_button_a,
    input wire ped_button_b,
    output wire a_ns_green, a_ns_yellow, a_ns_red,
    output wire a_ew_green, a_ew_yellow, a_ew_red,
    output wire b_ns_green, b_ns_yellow, b_ns_red,
    output wire b_ew_green, b_ew_yellow, b_ew_red,
    output wire ped_grant_a, ped_grant_b,
    output wire [3:0] state_a, state_b
);
    wire ped_req_a, ped_req_b;
    wire a_ns_start_pulse;
    wire b_ns_start_enable;

    ped_arbiter pedestrian_arbiter (
        .clk(clk), .rst_n(rst_n),
        .req_a(ped_req_a), .req_b(ped_req_b),
        .grant_a(ped_grant_a), .grant_b(ped_grant_b)
    );

    green_wave_coordinator #(
        .DELAY_CYCLES(GREEN_WAVE_DELAY),
        .COUNTER_WIDTH(COUNTER_WIDTH)
    ) green_wave (
        .clk(clk), .rst_n(rst_n),
        .master_ns_start(a_ns_start_pulse),
        .enable(!emergency_override),
        .slave_ns_start(b_ns_start_enable)
    );

    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .GREEN_TIME(12), .YELLOW_TIME(3), .RED_TIME(2),
        .PED_TIME(4), .MIN_GREEN_TIME(8), .MAX_GREEN_TIME(24),
        .DENSITY_STEP(2), .IS_MASTER(1)
    ) junction_a (
        .clk(clk), .rst_n(rst_n),
        .emergency_override(emergency_override),
        .ns_start_enable(1'b1),
        .traffic_density(traffic_density_a),
        .ped_button(ped_button_a), .ped_grant(ped_grant_a),
        .ped_request(ped_req_a),
        .ns_green(a_ns_green), .ns_yellow(a_ns_yellow), .ns_red(a_ns_red),
        .ew_green(a_ew_green), .ew_yellow(a_ew_yellow), .ew_red(a_ew_red),
        .ns_start_pulse(a_ns_start_pulse), .state_debug(state_a)
    );

    junction_controller #(
        .COUNTER_WIDTH(COUNTER_WIDTH),
        .GREEN_TIME(10), .YELLOW_TIME(3), .RED_TIME(2),
        .PED_TIME(4), .MIN_GREEN_TIME(8), .MAX_GREEN_TIME(22),
        .DENSITY_STEP(2), .IS_MASTER(0)
    ) junction_b (
        .clk(clk), .rst_n(rst_n),
        .emergency_override(emergency_override),
        .ns_start_enable(b_ns_start_enable),
        .traffic_density(traffic_density_b),
        .ped_button(ped_button_b), .ped_grant(ped_grant_b),
        .ped_request(ped_req_b),
        .ns_green(b_ns_green), .ns_yellow(b_ns_yellow), .ns_red(b_ns_red),
        .ew_green(b_ew_green), .ew_yellow(b_ew_yellow), .ew_red(b_ew_red),
        .ns_start_pulse(), .state_debug(state_b)
    );
endmodule
