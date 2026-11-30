/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_example (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

     // State parameters
    localparam [1:0] ZERO  = 2'd0,
                     ONE   = 2'd1,
                     TWO   = 2'd2,
                     THREE = 2'd3;

    reg  [3:0] actuators;
    reg  [1:0] state;
    wire [4:0] sensors;

    // Continuous assignments
    assign sensors       = ui_in[4:0];
    assign uo_out[3:0]   = actuators;
    assign uo_out[7:4]   = 4'b0000;
    assign uio_out       = 8'b00000000;
    assign uio_oe        = 8'b00000000;

    // Combinational output logic
    always @(*) begin
        case (state)
            ZERO:    actuators = 4'b0101;
            ONE:     actuators = 4'b1001;
            TWO:     actuators = 4'b1010;
            THREE:   actuators = 4'b0110;
            default: actuators = 4'b0101;
        endcase
    end

    // Sequential state transition logic with active-low reset
    always @(posedge clk) begin
        if (!rst_n) begin
            state <= ZERO;
        end else begin
            case (state)
                ZERO: begin
                    if (sensors == 5'b01010) 
                        state <= ONE;
                end
                ONE: begin
                    if (sensors == 5'b10110 || sensors == 5'b00110) 
                        state <= TWO;
                end
                TWO: begin
                    if (sensors == 5'b00101 || sensors == 5'b10101) 
                        state <= THREE;
                end
                THREE: begin
                    if (sensors == 5'b01001 || sensors == 5'b11001) 
                        state <= ZERO;
                end
                default: state <= ZERO;
            endcase
        end
    end


  // All output pins must be assigned. If not used, assign to 0.
  // assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
