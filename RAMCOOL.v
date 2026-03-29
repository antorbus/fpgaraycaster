`timescale 1ns / 1ps
module RAMCOOL (
    input wire                     clk,
    input wire                     wEn,
    input wire [32-1:0] addr,
    input wire [32-1:0]    dataIn,

    output reg [32-1:0]    dataOut = 0,
    
    input wire [32-1:0] addrVGA,
    output reg [3-1:0]    dataOutVGA);
    
    reg[3-1:0] ScreenArray[0:307200-1];
    reg[32-1:0] MemoryArray[307200:307200+9999];
     
    // initial begin
    //     if(MEMFILE > 0) begin
    //         $readmemh(MEMFILE, MemoryArray);
    //     end
    // end
    
    always @(posedge clk) begin
        dataOutVGA <= ScreenArray[addrVGA];

        if(wEn) begin
            if (addr<32'd307200) begin 
                ScreenArray[addr] = dataIn;
            end else begin
                MemoryArray[addr] = dataIn;
            end
        end else begin
            dataOut <= MemoryArray[addr];
        end
  
    end
endmodule
