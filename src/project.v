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

    reg [3:0] actuators; //Variables used for the design
    wire [4:0] sensors;
    reg [1:0] state;

    assign sensors[4:0] = ui_in[4:0]; //Passing variables to the template
    assign uo_out[3:0] = actuators[3:0];
    assign uo_out [7:4] = 0;

    parameter zero = 0, one = 1, two = 2, three = 3;

always @(state)
begin
  case (state)
     zero: actuators = 4'b0101;
           uo_out[3:0] = actuators[3:0];
     one: actuators = 4'b1001;
          uo_out[3:0] = actuators[3:0];
     two: actuators = 4'b1010;
          uo_out[3:0] = actuators[3:0];
     three: actuators = 4'b0110;
            uo_out[3:0] = actuators[3:0];
     default: actuators = 4'b0101;
              uo_out[3:0] = actuators[3:0];             
  endcase
end

always @(posedge clk)
    sensors[4:0] = ui_in[4:0];
begin
   case (state)
     zero: if (sensors == 5'b01010)
           state = one;
           else
           state = zero;
     one: if (sensors == 5'b10110)
          state = two;
          else if (sensors == 5'b00110)
          state = two;
          else
          state = one;
     two: if (sensors == 5'b00101)
          state = three;
          else if (sensors == 5'b10101)
          state = three;
          else
          state = two;
   three: if (sensors == 5'b01001)
          state = zero;
          else if (sensors == 5'b11001)
          state = zero;
          else
          state = three;
     default: state = zero;
   endcase
end


  // All output pins must be assigned. If not used, assign to 0.
  // assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
