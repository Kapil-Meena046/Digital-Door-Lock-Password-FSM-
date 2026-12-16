// Code your design here
`timescale 1ns/1ps

module door_lock (
    input clk,
    input rst,
    input key_bit,
    input key_valid,
    output unlock
);

    // Define FSM states
    localparam S0 = 3'b000;
    localparam S1 = 3'b001;
    localparam S2 = 3'b010;
    localparam S3 = 3'b011;
    localparam S4 = 3'b100;

    reg [2:0] state;

    // State transition logic
    always @(posedge clk or posedge rst) begin

        if (rst)
            state <= S0;

        else if (key_valid) begin

            case (state)

                S0: begin
                    if (key_bit)
                        state <= S1;
                    else
                        state <= S0;
                end

                S1: begin
                    if (!key_bit)
                        state <= S2;
                    else
                        state <= S1;
                end

                S2: begin
                    if (key_bit)
                        state <= S3;
                    else
                        state <= S0;
                end

                S3: begin
                    if (key_bit)
                        state <= S4;
                    else
                        state <= S0;
                end

                S4: state <= S4;

                default: state <= S0;

            endcase
        end
    end

    // Unlock output logic
    assign unlock = (state == S4);

endmodule