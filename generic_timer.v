`timescale 1ns/1ps
module generic_timer #(
    parameter integer COUNTER_WIDTH = 16
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  start,
    input  wire [COUNTER_WIDTH-1:0] count_target,
    output reg                   done
);
    reg [COUNTER_WIDTH-1:0] count;

    always @(posedge clk) begin
        if (!rst_n) begin
            count <= {COUNTER_WIDTH{1'b0}};
            done  <= 1'b0;
        end else begin
            done <= 1'b0;
            if (!start) begin
                count <= {COUNTER_WIDTH{1'b0}};
            end else if (count_target == {COUNTER_WIDTH{1'b0}}) begin
                count <= {COUNTER_WIDTH{1'b0}};
                done  <= 1'b1;
            end else if (count >= count_target - 1'b1) begin
                count <= {COUNTER_WIDTH{1'b0}};
                done  <= 1'b1;
            end else begin
                count <= count + 1'b1;
            end
        end
    end
endmodule
