`timescale 1ns / 1ps

module regfile (
	input clock, ctrl_writeEnable, ctrl_reset,
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB,
	input [7:0] ascii,
	input [31:0] data_writeReg,
	output [31:0] data_readRegA, data_readRegB
);
   `define ascii_A  8'h41
   `define ascii_W  8'h57
   `define ascii_S  8'h53
   `define ascii_D  8'h44
   `define ascii_Q  8'h51
   `define ascii_E  8'h45

    wire A_pressed, W_pressed, E_pressed, Q_pressed, S_pressed, D_pressed;
    assign A_pressed = (ascii == `ascii_A);
    assign W_pressed = (ascii == `ascii_W);
    assign S_pressed = (ascii == `ascii_S);
    assign D_pressed = (ascii == `ascii_D);
    assign Q_pressed = (ascii == `ascii_Q);
    assign E_pressed = (ascii == `ascii_E);

	wire [31:0] reg_data[31:1];
	wire [31:0] decoded_write, decoded_readA, decoded_readB;
    reg [14:0] slow_counter;
    reg [20:0] really_slow_counter;
    reg mov_we, rot_we;
    always @(posedge clock )begin
        slow_counter <= slow_counter + 1;
        really_slow_counter <= really_slow_counter +1;
        if (slow_counter == 15'b10000) begin
            mov_we = 1'b1;
        end else begin
            mov_we = 1'b0;
        end
        if (really_slow_counter == 21'b10000) begin
            rot_we = 1'b1;
        end else begin
            rot_we = 1'b0;
        end
    end
	decoder #(.WIDTH(5)) dec_write(.select(ctrl_writeReg), .enable(ctrl_writeEnable), .out(decoded_write));
	decoder #(.WIDTH(5)) dec_readA(.select(ctrl_readRegA), .enable(1'b1), .out(decoded_readA));
	decoder #(.WIDTH(5)) dec_readB(.select(ctrl_readRegB), .enable(1'b1), .out(decoded_readB));

	assign data_readRegA = decoded_readA[0] ? 32'b0 : 32'bz;
	assign data_readRegB = decoded_readB[0] ? 32'b0 : 32'bz;
	wire [31:0] writer [31:1];
	wire enable_wire_reg [31:1];
	wire [5:0] temp_data;
	genvar i;
	generate
		for (i = 1; i<32; i=i+1) begin
		    if (i==16) begin
		      assign writer[i] = W_pressed || S_pressed ? W_pressed ? reg_data[i] +1 : reg_data[i] -1 :  data_writeReg;
		      assign enable_wire_reg[i] = mov_we && (W_pressed || S_pressed);
		    end
		    else if (i == 17) begin
		     assign writer[i] = A_pressed || D_pressed ? A_pressed ? reg_data[i] -1 : reg_data[i] +1 :  data_writeReg;
		     assign enable_wire_reg[i] = mov_we && (A_pressed || D_pressed);
		    end
		    else if (i == 18) begin
		     assign writer[i] = Q_pressed || E_pressed ? Q_pressed ? {26'b0,  {reg_data[i] -1}[5:0]} : {26'b0,  {reg_data[i] +1}[5:0]} :  data_writeReg;
		     assign enable_wire_reg[i] = rot_we && (Q_pressed || E_pressed);

		    end
		    else begin
		        assign writer[i] = data_writeReg;
		        assign enable_wire_reg[i] = decoded_write[i];
		    end
			registerff #(32) my_register (.q( reg_data[i]),.d(writer[i]),.clk(clock), .en(enable_wire_reg[i]), .clr(ctrl_reset));
			assign data_readRegA = decoded_readA[i] ? reg_data[i] : 32'bz;
			assign data_readRegB = decoded_readB[i] ? reg_data[i] : 32'bz;
		end
	endgenerate

endmodule


module decoder #(parameter WIDTH=1)(
    input [WIDTH-1:0] select,
    input enable,
    output [(1<<WIDTH)-1:0] out
);
    assign out = enable << select;
endmodule



module registerff #(parameter WIDTH = 1) (
    output reg [WIDTH-1:0] q,
    input [WIDTH-1:0] d,
    input clk, en, clr
);

    initial begin
        q = {WIDTH{1'b0}};
    end


    always @(posedge clk ) begin
        if (clr) begin
            q <= {WIDTH{1'b0}};
        end
        else if (en) begin
            q <= d;
        end
    end
endmodule
