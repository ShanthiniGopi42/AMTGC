`timescale 1ns/1ps
module tb_amtgc_top;
    reg clk=0, rst_n=0, emergency_override=0;
    reg [2:0] traffic_density_a=0, traffic_density_b=0;
    reg ped_button_a=0, ped_button_b=0;
    wire a_ns_green,a_ns_yellow,a_ns_red,a_ew_green,a_ew_yellow,a_ew_red;
    wire b_ns_green,b_ns_yellow,b_ns_red,b_ew_green,b_ew_yellow,b_ew_red;
    wire ped_grant_a,ped_grant_b;
    wire [3:0] state_a,state_b;
    integer errors=0, grant_a_count=0, grant_b_count=0, cycles=0;
    integer a_start_cycle=-1, b_start_cycle=-1;
    amtgc_top #(.GREEN_WAVE_DELAY(5),.COUNTER_WIDTH(16)) dut(
        .clk(clk),.rst_n(rst_n),.emergency_override(emergency_override),
        .traffic_density_a(traffic_density_a),.traffic_density_b(traffic_density_b),
        .ped_button_a(ped_button_a),.ped_button_b(ped_button_b),
        .a_ns_green(a_ns_green),.a_ns_yellow(a_ns_yellow),.a_ns_red(a_ns_red),
        .a_ew_green(a_ew_green),.a_ew_yellow(a_ew_yellow),.a_ew_red(a_ew_red),
        .b_ns_green(b_ns_green),.b_ns_yellow(b_ns_yellow),.b_ns_red(b_ns_red),
        .b_ew_green(b_ew_green),.b_ew_yellow(b_ew_yellow),.b_ew_red(b_ew_red),
        .ped_grant_a(ped_grant_a),.ped_grant_b(ped_grant_b),
        .state_a(state_a),.state_b(state_b)
    );
    always #5 clk=~clk;
    always @(posedge clk) begin
        cycles <= cycles+1;
        if (a_ns_green && a_ew_green) errors <= errors+1;
        if (b_ns_green && b_ew_green) errors <= errors+1;
        if (ped_grant_a) grant_a_count <= grant_a_count+1;
        if (ped_grant_b) grant_b_count <= grant_b_count+1;
        if (a_ns_green && a_start_cycle<0) a_start_cycle <= cycles;
        if (b_ns_green && b_start_cycle<0) b_start_cycle <= cycles;
    end
    initial begin
        repeat(3) @(posedge clk); #1; rst_n=1;
        repeat(60) @(posedge clk);
        ped_button_a=1; ped_button_b=1;
        repeat(2) @(posedge clk); #1; ped_button_a=0; ped_button_b=0;
        repeat(50) @(posedge clk);
        emergency_override=1;
        repeat(2) @(posedge clk);
        #1;
        if (!(a_ns_red && a_ew_red && b_ns_red && b_ew_red))
            errors=errors+1;
        emergency_override=0;
        repeat(80) @(posedge clk);
        if (errors==0) $display("PASS: tb_amtgc_top basic integration checks");
        else $display("FAIL: tb_amtgc_top errors=%0d",errors);
        $display("Observed grants: A=%0d B=%0d",grant_a_count,grant_b_count);
        $display("First NS green cycles: A=%0d B=%0d",a_start_cycle,b_start_cycle);
        $finish;
    end
endmodule
