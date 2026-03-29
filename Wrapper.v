`timescale 1ns / 1ps
/**
 *
 * READ THIS DESCRIPTION:
 *
 * This is the Wrapper module that will serve as the header file combining your processor,
 * RegFile and Memory elements together.
 *
 * This file will be used to generate the bitstream to upload to the FPGA.
 * We have provided a sibling file, Wrapper_tb.v so that you can test your processor's functionality.
 *
 * We will be using our own separate Wrapper_tb.v to test your code. You are allowed to make changes to the Wrapper files
 * for your own individual testing, but we expect your final processor.v and memory modules to work with the
 * provided Wrapper interface.
 *
 * Refer to Lab 5 documents for detailed instructions on how to interface
 * with the memory elements. Each imem and dmem modules will take 12-bit
 * addresses and will allow for storing of 32-bit values at each address.
 * Each memory module should receive a single clock. At which edges, is
 * purely a design choice (and thereby up to you).
 *
 * You must change line 36 to add the memory file of the test you created using the assembler
 * For example, you would add sample inside of the quotes on line 38 after assembling sample.s
 *
 **/

module Wrapper (
	input clock, reset, 		// Reset Signal
	output hSync, 		// H Sync Signal
	output vSync, 		// Veritcal Sync Signal
	output[3:0] VGA_R,  // Red Signal Bits
	output[3:0] VGA_G,  // Green Signal Bits
	output[3:0] VGA_B,  // Blue Signal Bits
	inout ps2_clk,
	inout ps2_data,
	input BTNU,
	input BTND,
	input BTNL,
	input BTNR
//	output[9:0] LED
	);

	localparam FILES_PATH = "C:/Users/at450/Desktop/ECE350proj/";
    wire rwe, mwe;
	wire[4:0] rd, rs1, rs2;
	wire[31:0] instAddr, instData,
		rData, regA, regB,
		memAddr, memDataIn, memDataOut;
	localparam
		VIDEO_WIDTH = 640,  // Standard VGA Width
		VIDEO_HEIGHT = 480; // Standard VGA Height
	wire active, screenEnd;
	wire[9:0] x;
	wire[8:0] y;
	wire clk25, clk50; // 25MHz clock
    	reg[1:0] pixCounter = 0;      // Pixel counter to divide the clock
    assign clk25 = pixCounter[1]; // Set the clock high whenever the second bit (2) is high
	assign 	clk50 = pixCounter[0];
	always @(posedge clock) begin
		pixCounter <= pixCounter + 1; // Since the reg is only 2 bits, it will reset every 4 cycles
	end

	 ROM #(.MEMFILE({FILES_PATH, "asmfiles/raycaster.mem"}))
	 InstMem(.clk(clk50),
	 	.addr(instAddr),
	 	.dataOut(instData));

	VGATimingGenerator #(
		.HEIGHT(VIDEO_HEIGHT), // Use the standard VGA Values
		.WIDTH(VIDEO_WIDTH))
	Display(
		.clk25(clk25),  	   // 25MHz Pixel Clock
		.reset(reset),		   // Reset Signal
		.screenEnd(screenEnd), // High for one cycle when between two frames
		.active(active),	   // High when drawing pixels
		.hSync(hSync),  	   // Set Generated H Signal
		.vSync(vSync),		   // Set Generated V Signal
		.x(x), 				   // X Coordinate (from left)
		.y(y)); 			   // Y Coordinate (from top)

	wire [7:0] new_scancode;
	reg [7:0] old_scancode;
	wire data_available;
	wire [7:0] ascii_value;
	localparam
		//PIXEL_COUNT = 32'd307200, 	             // Number of pixels on the screen
		BITS_PER_COLOR = 12,
		PALETTE_COLOR_COUNT = 256,
		PALETTE_ADDRESS_WIDTH = $clog2(PALETTE_COLOR_COUNT) + 1;

	wire[31:0] imgAddress;
	wire[PALETTE_ADDRESS_WIDTH-1:0] colorAddr;
	assign imgAddress = x + 640*y;

	wire[BITS_PER_COLOR-1:0] colorData;

	RAM #(
		.DEPTH(PALETTE_COLOR_COUNT),
		.DATA_WIDTH(BITS_PER_COLOR),
		.ADDRESS_WIDTH(PALETTE_ADDRESS_WIDTH),
		.MEMFILE({FILES_PATH, "colors.mem"}))
	ColorPalette(
		.clk(clk25),
		.addr(colorAddr),
		.dataOut(colorData),
		.wEn(1'b0));

	wire[BITS_PER_COLOR-1:0] colorSelect;
	wire[BITS_PER_COLOR-1:0] colorOut;
	assign colorSelect = colorData;
	assign colorOut = active ? colorSelect  : 12'd0;

	assign {VGA_R, VGA_G, VGA_B} = colorOut;

	 processor CPU(.clock(clk50), .reset(reset),

	 	.address_imem(instAddr), .q_imem(instData),

	 	.ctrl_writeEnable(rwe),     .ctrl_writeReg(rd),
	 	.ctrl_readRegA(rs1),     .ctrl_readRegB(rs2),
	 	.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),

	 	.wren(mwe), .address_dmem(memAddr),
	 	.data(memDataIn), .q_dmem(memDataOut));


	 regfile RegisterFile(.clock(clk50),
	       .ascii(ascii_value),
	 	.ctrl_writeEnable(rwe), .ctrl_reset(reset),
	 	.ctrl_writeReg(rd),
	 	.ctrl_readRegA(rs1), .ctrl_readRegB(rs2),
	 	.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB));


	 RAMCOOL ProcMem(

	 	.clk(clk50),
	 	.addr(memAddr),
	 	.dataIn(memDataIn),
	 	.dataOut(memDataOut),
	 	.addrVGA(imgAddress),
	 	.dataOutVGA(colorAddr),
	 	.wEn(mwe));

    Ps2Interface USB_to_Ps2(.ps2_clk(ps2_clk), .ps2_data(ps2_data), .rst( reset ), .clk(clock),
                    .tx_data(8'd0), .write_data(1'b0),
                    .rx_data(new_scancode), .read_data(data_available));


reg break_code;



initial begin

    old_scancode = 8'h00;

    break_code = 1'b0;
end



always @(posedge clock ) begin
    if (reset) begin
        old_scancode = 8'h00;
        break_code = 1'b0;
    end
    else if (data_available) begin
        if (new_scancode == 8'hF0) begin
            break_code <= 1'b1;

    end
        else begin
            if (break_code) begin
                old_scancode <= 8'h00;
                break_code <= 1'b0;
            end
            else begin
               old_scancode <= new_scancode;
            end
       end
    end
end




	RAM #(
		.DEPTH(256),
		.DATA_WIDTH(8),
		.ADDRESS_WIDTH(8),
		.MEMFILE({FILES_PATH, "ascii.mem"}))
	scandcode_to_ascii(
		.clk(clock),
		.addr(old_scancode),
		.dataOut(ascii_value),
		.wEn(1'b0));



endmodule
