`timescale 1ns/1ps
`timescale 1ns/1ps
module running_sum (
    input wire clk,
    input wire reset,
    input wire start,
    input wire enable,
    input wire [7:0] n,
    output reg [14:0] sum,
    output wire done
);

    localparam IDLE     = 2'b00;
    localparam RUNNING  = 2'b01;
    localparam FINISHED = 2'b10;

    reg [1:0] state;
    reg [7:0] counter;
    reg [7:0] n_reg;

    assign done = (state == FINISHED);

    always @(posedge clk) begin
        if (reset) begin
            state   <= IDLE;
            counter <= 0;
            n_reg   <= 0;
            sum     <= 0;
        end else begin
            case (state)

                IDLE, FINISHED: begin
                    if (start) begin
                        n_reg   <= n;
                        counter <= 0;
                        sum     <= 0;

                        if (n == 0)
                            state <= FINISHED;
                        else
                            state <= RUNNING;
                    end
                end

                RUNNING: begin
                    if (enable) begin
                        sum <= sum + counter;
                        counter <= counter + 1'b1;

                        if (counter == n_reg - 1'b1)
                            state <= FINISHED;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
