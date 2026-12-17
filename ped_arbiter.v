`timescale 1ns/1ps
module ped_arbiter(
    input  wire clk,
    input  wire rst_n,
    input  wire req_a,
    input  wire req_b,
    output reg  grant_a,
    output reg  grant_b
);
    reg prefer_a;
    reg served_a;
    reg served_b;

    // A requester receives at most one grant until its request is withdrawn.
    // This prevents repeated grants while the controller is consuming a pulse.
    always @(posedge clk) begin
        if (!rst_n) begin
            prefer_a <= 1'b1;
            served_a <= 1'b0;
            served_b <= 1'b0;
            grant_a  <= 1'b0;
            grant_b  <= 1'b0;
        end else begin
            grant_a <= 1'b0;
            grant_b <= 1'b0;

            if (!req_a) served_a <= 1'b0;
            if (!req_b) served_b <= 1'b0;

            if (req_a && req_b) begin
                if (prefer_a && !served_a) begin
                    grant_a <= 1'b1;
                    served_a <= 1'b1;
                    prefer_a <= 1'b0;
                end else if (!prefer_a && !served_b) begin
                    grant_b <= 1'b1;
                    served_b <= 1'b1;
                    prefer_a <= 1'b1;
                end else if (!served_a) begin
                    grant_a <= 1'b1;
                    served_a <= 1'b1;
                    prefer_a <= 1'b0;
                end else if (!served_b) begin
                    grant_b <= 1'b1;
                    served_b <= 1'b1;
                    prefer_a <= 1'b1;
                end
            end else if (req_a && !served_a) begin
                grant_a <= 1'b1;
                served_a <= 1'b1;
                prefer_a <= 1'b0;
            end else if (req_b && !served_b) begin
                grant_b <= 1'b1;
                served_b <= 1'b1;
                prefer_a <= 1'b1;
            end
        end
    end
endmodule
