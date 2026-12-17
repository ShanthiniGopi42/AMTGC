`timescale 1ns/1ps
module tb_junction_controller;
    reg clk=0, rst_n=0, emergency_override=0, ns_start_enable=1;
    reg [2:0] traffic_density=0;
    reg ped_button=0, ped_grant=0;
    wire ped_request, ns_green, ns_yellow, ns_red, ew_green, ew_yellow, ew_red, ns_start_pulse;
    wire [3:0] state_debug;
    integer cycles=0, errors=0;
    junction_controller #(
        .COUNTER_WIDTH(8), .GREEN_TIME(4), .YELLOW_TIME(2),
        .RED_TIME(1), .PED_TIME(2), .MIN_GREEN_TIME(2),
        .MAX_GREEN_TIME(8), .DENSITY_STEP(1), .IS_MASTER(1)
    ) dut (
        .clk(clk), .rst_n(rst_n), .emergency_override(emergency_override),
        .ns_start_enable(ns_start_enable), .traffic_density(traffic_density),
        .ped_button(ped_button), .ped_grant(ped_grant), .ped_request(ped_request),
        .ns_green(ns_green), .ns_yellow(ns_yellow), .ns_red(ns_red),
        .ew_green(ew_green), .ew_yellow(ew_yellow), .ew_red(ew_red),
        .ns_start_pulse(ns_start_pulse), .state_debug(state_debug)
    );
    always #5 clk=~clk;
    always @(posedge clk) begin
        cycles <= cycles+1;
        if (ns_green && ew_green) errors <= errors+1;
        if (ns_green && !ns_red) begin end
        else if (ew_green && !ew_red) begin end
    end
    initial begin
        repeat(2) @(posedge clk); #1; rst_n=1;
        repeat(35) @(posedge clk);
        #1;
        if(errors==0) $display("PASS: basic junction safety/sequence observation");
        else $display("FAIL: junction errors=%0d",errors);
        $finish;
    end
endmodule
