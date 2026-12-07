
//=======================================================
//  Deena Qannan
//	 11/16/2026
//=======================================================

module SequentialLogic(

	//////////// CLOCK //////////
	input 		          		ADC_CLK_10,
	input 		          		MAX10_CLK1_50,
	input 		          		MAX10_CLK2_50,

	//////////// SEG7 //////////
	output		     [7:0]		HEX0,
	output		     [7:0]		HEX1,
	output		     [7:0]		HEX2,
	output		     [7:0]		HEX3,
	output		     [7:0]		HEX4,
	output		     [7:0]		HEX5,

	//////////// KEY //////////
	input 		     [1:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// SW //////////
	input 		     [9:0]		SW
);



//=======================================================
//  REG/WIRE declarations
//=======================================================
reg [31:0] CDIV; // define 32-bit counter
wire DCLK; // clock output to other modules
 
	always @(*) begin // start always block
		if (DCLK==0)
			CDIV = 0; // if CLK off, reset counter
		else
			CDIV = CDIV+1; // otherwise count up
	end // end clock counter
	

	always @(posedge MAX10_CLK1_50) begin
		if (DCLK == 0) 
			CDIV <= 0;
		else
			CDIV <= CDIV + 1;
	end

wire CRES;
assign CRES = CDIV[28]; // fixed delay from 50 MHz clock
RSNAND CLK(KEY[0], CRES, DCLK, LEDR[9]); // see figure 4 below

wire [3:0] BC;
wire [3:0] PC;

//=======================================================
//  Structural coding
//=======================================================

//Part 1: flip flops
RSNAND LED01(KEY[1], KEY[0], LEDR[1], LEDR[0]); // RS FF using NAND gates
RSNOR LED23(~KEY[1], ~KEY[0], LEDR[3], LEDR[2]); // RS FF using NOR gates
DL LED4(SW[1], SW[4], LEDR[4]); // D-latch
DF LED5(DCLK, SW[5], LEDR[5]); // D-FF, positive edge
DF LED6(~DCLK, SW[6], LEDR[6]); // D-FF, negative edge
TF LED7(DCLK, SW[7], LEDR[7]); // T-FF
JKF LED8(DCLK, SW[9:8], LEDR[8]);

endmodule

// Part 2: Counters 

//4 bit binary counter
TCounter COUNT0(DCLK, BC);
Seg7 Dig0(BC, HEX0);

//Polynomial counter, 4-bit
DCounter COUNT1(DCLK, PC);
Seg7 Dig5(PC, HEX1);

//Display binary bits of BC
Seg7 Dig1( BC[0], HEX2);
Seg7 Dig2( BC[1], HEX3);
Seg7 Dig3( BC[2], HEX4);
Seg7 Dig4( BC[3], HEX5);
endmodule


module RSNAND(input a, b, output reg q, qn);
	always@(*) begin
		q <=~(a & qn);
		qn <=~(b & q);
	end
endmodule


module RSNOR(input a, b, output reg q, qn);
	always@(*) begin
		q <= ~(~a | qn);
		qn <= ~(~b | q);
	end
endmodule


module DL(input en, d, output reg q);
	always@(*) 
		if (en)
			q <= d; // switch 1 (enable) must be up for switch 4 to control the the LED
endmodule


module DF(input clock, d, output reg q);
	always @(posedge clock)  //turn switch 5 to a, click top button to turn on LED, 
										//switch 5 back to 0 and click top button again to turn off LED
		q <= d;
endmodule


module TF(input clock, t, output reg q);
	always@(posedge clock) 
		if (t)
			q <= ~q;  // turn on switch 7, reset can turn on and off LED7
endmodule


module JKF(input clock, input [1:0] jk, output reg q);
	always@(posedge clock) 
			case(jk)
				2'b00: q <= q;
				2'b01: q<= 0;
				2'b10: q<= 1;
				2'b11: q<= ~q;
			endcase
	

endmodule


/*
How to convert JK FF into TFF: 
Put SW[7] up and generate clock pulses. LEDR[0] should toggle with every rising edge.
Put SW[7] down and it should hold its current state.
*/

//Part 2
module TCounter (input clock, output [3:0] BC);
TF BC0(clock, 1, BC[0]); // 1st stage
TF BC1(clock, BC[0], BC[1]); // 2nd stage
TF BC2(clock, &BC[1:0], BC[2]); // 3rd stage, note use of & reduction operator
TF BC3(clock, &BC[2:0], BC[3]); // 4th stage

endmodule


module Seg7(input [3:0] x,output reg [7:0] HEX);
always @(*) begin
	case (x)
		4'h0: HEX = 8'b11000000;
		4'h1: HEX = 8'b11111001;
		4'h2: HEX = 8'b10100100;
		4'h3: HEX = 8'b10110000;
		4'h4: HEX = 8'b10011001;
		4'h5: HEX = 8'b10010010;
		4'h6: HEX = 8'b10000010;
		4'h7: HEX = 8'B11111000;
		4'h8: HEX = 8'b10000000;
		4'h9: HEX = 8'b10010000;
		4'hA: HEX = 8'b10001000;
		4'hB: HEX = 8'b10000011;
		4'hC: HEX = 8'b11000110;
		4'hD: HEX = 8'b10100001;
		4'hE: HEX = 8'b10000110;
		4'hF: HEX = 8'b10001110;
		default: HEX = 8'b11111111;
		endcase
	end
endmodule



module DCounter (input clock, output [3:0] PC);

DF PC0(clock, (~PC[2]^PC[3]), PC[0]); // 1st stage FF data is XNOR of last bits)
DF PC1(clock, PC[0], PC[1]); // 2nd stage FF
DF PC2(clock, PC[1], PC[2]); // 3rd stage FF
DF PC3(clock, PC[2], PC[3]); // 3rd stage FF

endmodule



