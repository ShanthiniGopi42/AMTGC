`timescale 1ns/1ps
module tb_generic_timer;
    reg clk=0, rst_n=0, start=0;
    reg [7:0] target=0;
    wire done;
    integer errors=0;
    generic_timer #(.COUNTER_WIDTH(8)) dut(
        .clk(clk), .rst_n(rst_n), .start(start),
        .count_target(target), .done(done)
    );
    always #5 clk=~clk;

    task tick;
        begin @(posedge clk); #1; end
    endtask

    initial begin
        repeat(2) tick;
        rst_n=1;
        target=3; start=1;
        tick(); if(done) errors=errors+1;
        tick(); if(done) errors=errors+1;
        tick(); if(!done) errors=errors+1;
        start=0; tick();
        target=5; start=1;
        repeat(4) tick();
        if(done) errors=errors+1;
        tick(); if(!done) errors=errors+1;
        start=0; tick();
        target=0; start=1; tick();
        if(!done) errors=errors+1;
        if(errors==0) $display("PASS: tb_generic_timer");
        else $display("FAIL: tb_generic_timer errors=%0d",errors);
        $finish;
    end
endmodule
