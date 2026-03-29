`timescale 1ns / 1ps

module processor(
    input clock, reset, // I: The master clock // I: A reset signal

    // Imem
    output [31:0] address_imem, // O: The address of the data to get from imem
    input [31:0] q_imem,        // I: The data from imem

    // Dmem
    output [31:0] address_dmem, data, // O: The address of the data to get or put from/to dmem
                                       // O: The data to write to dmem
    output wren,                       // O: Write enable for dmem
    input [31:0] q_dmem,               // I: The data from dmem

    // Regfile
    output ctrl_writeEnable,           // O: Write enable for RegFile
    output [4:0] ctrl_writeReg,
    output [4:0] ctrl_readRegA, ctrl_readRegB, // O: Register to write to in RegFile.
                                                              // O: Register to read from port A of RegFile
                                                              // O: Register to read from port B of RegFile

    output [31:0] data_writeReg,       // O: Data to write to for RegFile
    input [31:0] data_readRegA, data_readRegB  // I: Data from port A of RegFile
                                               // I: Data from port B of RegFile
);

// Register params
`define RSTATUS_REG   5'd30
`define RA_REG        5'd31 // For jal


// ALU operation
`define ALUOP_ADD     5'b00000
`define ALUOP_SUB     5'b00001
`define ALUOP_AND     5'b00010
`define ALUOP_OR      5'b00011
`define ALUOP_SLL     5'b00100
`define ALUOP_SRA     5'b00101
`define ALUOP_MUL     5'b00110
`define ALUOP_DIV     5'b00111

// NEW
`define ALUOP_XOR     5'b01000 // xor
`define ALUOP_NOR     5'b01001 // nor
`define ALUOP_SRL     5'b01010 // shift right logical
`define ALUOP_SLT     5'b01011 // set less than (set to one)
`define ALUOP_FMUL    5'b01100 // float mult
`define ALUOP_FDIV    5'b01101 // float div
`define ALUOP_FADD    5'b01110 // float add
`define ALUOP_FSUB    5'b01111 // float sub
`define ALUOP_FTI     5'b10000 // float to int
`define ALUOP_ITF     5'b10001 // int to float

// Opcode parameters
`define OPCODE_RTYPE  5'b00000
`define OPCODE_J      5'b00001
`define OPCODE_BNE    5'b00010
`define OPCODE_JAL    5'b00011
`define OPCODE_JR     5'b00100
`define OPCODE_ADDI   5'b00101
`define OPCODE_BLT    5'b00110
`define OPCODE_SW     5'b00111
`define OPCODE_LW     5'b01000
`define OPCODE_BEX    5'b10110
`define OPCODE_SETX   5'b10101

//New
`define OPCODE_BEQ    5'b01100 // beq branch equal
`define OPCODE_BGE    5'b01101 // bge branch greater or equal
`define OPCODE_BLE    5'b01110 // ble branch less or equal
`define OPCODE_BGT    5'b01111 // bgt branch greater or than
`define OPCODE_MULTI  5'b01010 // multi
`define OPCODE_DIVI   5'b01011 // divi


wire global_enable;
wire [31:0] pc, d_pc;
wire [31:0] f_instruction, _d_instruction;

wire [4:0] d_opcode, _d_rs, _d_rt, _d_rd, d_shamt, d_aluop ;
wire [31:0] d_instruction, d_immediate, d_target;

wire [4:0] d_rs, d_rt, d_rd;


wire load_use_stall;

wire [4:0] e_shamt, e_aluop, m_rd, w_rd;

wire [31:0] e_target, e_immediate, _m_data_writeReg;


wire [4:0] _e_opcode ;
wire _e_ctrl_writeEnable;
wire [4:0] _e_rd ;
wire [31:0] _e_data_writeReg ;

wire  [4:0] e_opcode, e_rs, e_rt, e_rd;
wire e_ctrl_writeEnable;

wire [63:0] full_prod;
wire [31:0] exception;
wire exception_flag, _exception_flag;
wire [31:0] e_data_writeReg, e_data;
wire [31:0] e_next_pc;
wire [31:0] e_address_dmem;

wire [31:0] alu_A, alu_B;
wire[31:0] e_pc;
wire[31:0] e_data_readRegA, e_data_readRegB;

wire d_ctrl_writeEnable;
wire d_wren;

wire [4:0]  m_opcode, w_opcode;
wire [31:0] d_forwardedDataA, d_forwardedDataB;

wire [31:0] m_data_writeReg, m_data, m_address_dmem, w_data_writeReg;


wire ctrl_div, div_ongoing, div_rdy;

wire e_wren, m_wren, m_ctrl_writeEnable, w_ctrl_writeEnable;

wire forwardA_E_from_M, forwardA_E_from_W;
wire forwardB_E_from_M, forwardB_E_from_W;
wire  forwardA_D_from_M;
wire  forwardB_D_from_M;

wire e_diff_pc;
wire _e_diff_pc;
reg [31:0] next_pc;
reg start;
//

//assign global_enable = 1'b1;

// initial begin
//     e_diff_pc = 1'b0;
//     e_next_pc = 32'b0;
//     exception_flag = 1'b0;
// end
initial begin
    next_pc = 32'b0;
    start = 1'b0;
end
//fetch

registerff #(32) pc_reg (.d(next_pc),
                         .q(pc),
                         .clk(!clock),
                         .en(global_enable && !exception_flag && !load_use_stall),
                         .clr(reset));

always @(*) begin
    if (start) begin
        next_pc = e_diff_pc ? e_next_pc : pc + 32'd1;
    end
end

always @(posedge clock) begin
    start = 1'b1;
end

assign address_imem = pc;

assign f_instruction = e_diff_pc ? 32'b0 : q_imem;

//fetch decode
registerff #(32) fd_instr_reg ( .d(f_instruction),
                                .q(_d_instruction),
                                .clk(!clock),
                                .en(global_enable && !exception_flag && !load_use_stall),
                                .clr(reset || e_diff_pc  ));
registerff #(32) fd_pc_reg (.d(pc),
                            .q(d_pc),
                            .clk(!clock),
                            .en(global_enable && !exception_flag && !load_use_stall),
                            .clr(reset || e_diff_pc  ));



//decode



assign forwardA_D_from_M = (d_rs != 5'd0) && (d_rs == m_rd) && m_ctrl_writeEnable;


assign forwardB_D_from_M = (d_rt != 5'd0) && (d_rt == m_rd) && m_ctrl_writeEnable;

assign d_forwardedDataA = forwardA_D_from_M ? m_data_writeReg : data_readRegA;

assign d_forwardedDataB = forwardB_D_from_M ? m_data_writeReg : data_readRegB;


assign d_instruction =  load_use_stall || _e_diff_pc ? 32'b0 : _d_instruction; //    _e_diff_pc ? 32'b0 :
assign d_opcode = d_instruction[31:27];
assign _d_rd = d_instruction[26:22];
assign _d_rs = d_instruction[21:17];
assign _d_rt = d_instruction[16:12];
assign d_shamt = d_instruction[11:7];
assign d_aluop = d_instruction[6:2];
assign d_immediate = {{15{d_instruction[16]}}, d_instruction[16:0]};
assign d_target = {5'b0, d_instruction[26:0]};

assign d_wren = (d_opcode == `OPCODE_SW) ? 1'b1 : 1'b0;



assign d_ctrl_writeEnable = ((d_opcode == `OPCODE_RTYPE) ||
                             (d_opcode == `OPCODE_ADDI) ||
                             (d_opcode == `OPCODE_MULTI) ||
                             (d_opcode == `OPCODE_DIVI) ||
                             (d_opcode == `OPCODE_LW) ||
                             (d_opcode == `OPCODE_JAL) ||
                             (d_opcode == `OPCODE_SETX)) ? 1'b1 : 1'b0;

assign d_rd = (d_opcode == `OPCODE_RTYPE ||
               d_opcode == `OPCODE_ADDI ||
               d_opcode == `OPCODE_MULTI ||
               d_opcode == `OPCODE_DIVI ||
               d_opcode == `OPCODE_LW) ? _d_rd :
              (d_opcode == `OPCODE_JAL) ? `RA_REG :
              (d_opcode == `OPCODE_SETX) ? `RSTATUS_REG :
              5'b0;

assign d_rs = (d_opcode == `OPCODE_RTYPE ||
               d_opcode == `OPCODE_ADDI ||
               d_opcode == `OPCODE_MULTI ||
               d_opcode == `OPCODE_DIVI ||
               d_opcode == `OPCODE_LW) ? _d_rs :
              (d_opcode == `OPCODE_SW ||
               d_opcode == `OPCODE_BNE ||
               d_opcode == `OPCODE_BEQ ||
               d_opcode == `OPCODE_BGE ||
               d_opcode == `OPCODE_BLT ||
               d_opcode == `OPCODE_BLE ||
               d_opcode == `OPCODE_BGT ||
               d_opcode == `OPCODE_JR) ? _d_rd :
              (d_opcode == `OPCODE_BEX) ? `RSTATUS_REG :
              5'b0;

assign d_rt = (d_opcode == `OPCODE_RTYPE) ? _d_rt :
              (d_opcode == `OPCODE_SW ||
               d_opcode == `OPCODE_BNE ||
               d_opcode == `OPCODE_BEQ ||
               d_opcode == `OPCODE_BGE ||
               d_opcode == `OPCODE_BLE ||
               d_opcode == `OPCODE_BGT ||
               d_opcode == `OPCODE_BLT) ? _d_rs :
              5'b0;

assign ctrl_readRegA = d_rs;
assign ctrl_readRegB = d_rt;


//decode execute
registerff #(32) de_pc_reg (.d(d_pc),
                            .q(e_pc),
                            .clk(!clock),
                            .en(global_enable && !exception_flag),
                            .clr(reset || e_diff_pc));
registerff #(1) de_wren_reg (
    .d(d_wren),
    .q(e_wren),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(1) de_rwe_reg (
    .d(d_ctrl_writeEnable),
    .q(e_ctrl_writeEnable),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(32) de_dataA_reg (
    .d(d_forwardedDataA),
    .q(e_data_readRegA),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(32) de_dataB_reg (
    .d(d_forwardedDataB),
    .q(e_data_readRegB),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_opcode_reg (
    .d(d_opcode),
    .q(e_opcode),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_rs_reg (
    .d(d_rs),
    .q(e_rs),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_rt_reg (
    .d(d_rt),
    .q(e_rt),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_rd_reg (
    .d(d_rd),
    .q(e_rd),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_shamt_reg (
    .d(d_shamt),
    .q(e_shamt),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(5) de_aluop_reg (
    .d(d_aluop),
    .q(e_aluop),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(32) de_immediate_reg (
    .d(d_immediate),
    .q(e_immediate),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));
registerff #(32) de_target_reg (
    .d(d_target),
    .q(e_target),
    .clk(!clock),
    .en(global_enable && !exception_flag),
    .clr(reset || e_diff_pc));





//execute

assign forwardA_E_from_M = (e_rs != 5'd0) && (e_rs == m_rd) && m_ctrl_writeEnable ;
assign forwardA_E_from_W = (e_rs != 5'd0) && (e_rs == w_rd) && w_ctrl_writeEnable ;

assign forwardB_E_from_M = (e_rt != 5'd0) && (e_rt == m_rd) && m_ctrl_writeEnable ;
assign forwardB_E_from_W = (e_rt != 5'd0) && (e_rt == w_rd) && w_ctrl_writeEnable ;


assign load_use_stall = 1'b0;
//  (e_opcode == `OPCODE_LW) &&
//     ((d_rs == e_rd) || (d_rt == e_rd)) &&
//     (e_rd != 5'b0) && (d_opcode != `OPCODE_SW);

assign alu_A = forwardA_E_from_M ? m_data_writeReg :
        forwardA_E_from_W ? data_writeReg :
        e_data_readRegA;

assign alu_B = forwardB_E_from_M ? m_data_writeReg :
        forwardB_E_from_W ? data_writeReg :
        e_data_readRegB;


wire [31:0] e_rtype_result, add_result, addi_result, sub_result, div_result;
wire add_overflow, addi_overflow, sub_overflow, mul_overflow;

// R-type


wire [31:0] fmul_result, fdiv_result, fadd_result, fsub_result, fti_result, itf_result;


fp_mul float_mul (
    .a(alu_A),
    .b(alu_B),
    .result(fmul_result)
);

fp_div float_div (
    .a(alu_A),
    .b(alu_B),
    .result(fdiv_result)
);

fp_add float_adder (
    .a(alu_A),
    .b(alu_B),
    .result(fadd_result)
);

fp_sub float_sub (
    .a(alu_A),
    .b(alu_B),
    .result(fsub_result)
);

fp_to_int intifier(
    .fp_in(alu_A),
    .int_out(fti_result)
);

int_to_fp fpifer(
    .in_int(alu_A),
    .fp_out(itf_result)
);

assign e_rtype_result = (e_aluop == `ALUOP_ADD) ? add_result :
                        (e_aluop == `ALUOP_SUB) ? sub_result :
                        (e_aluop == `ALUOP_AND) ? (alu_A & alu_B) :
                        (e_aluop == `ALUOP_OR)  ? (alu_A | alu_B) :
                        (e_aluop == `ALUOP_SLL) ? (alu_A << e_shamt) :
                        (e_aluop == `ALUOP_SRA) ? $signed($signed(alu_A) >>> e_shamt)  :
                        (e_aluop == `ALUOP_MUL) ? full_prod[31:0] :
                        (e_aluop == `ALUOP_DIV && alu_B != 0) ? div_result :
                        (e_aluop == `ALUOP_DIV && alu_B == 0) ? 32'd5 : //div 0
                        (e_aluop == `ALUOP_XOR) ? (alu_A ^ alu_B) :
                        (e_aluop == `ALUOP_NOR) ? ~(alu_A | alu_B) :
                        (e_aluop == `ALUOP_SRL) ? (alu_A >> e_shamt) :
                        (e_aluop == `ALUOP_FMUL) ? fmul_result :
                        (e_aluop == `ALUOP_FDIV) ? fdiv_result :
                        (e_aluop == `ALUOP_FADD) ? fadd_result :
                        (e_aluop == `ALUOP_FSUB) ? fsub_result :
                        (e_aluop == `ALUOP_FTI) ? fti_result :
                        (e_aluop == `ALUOP_ITF) ? itf_result :
                        (e_aluop == `ALUOP_SLT) ? (($signed(alu_A) < $signed(alu_B)) ? 32'b1 : 32'b0) :
                        32'b0;


assign e_diff_pc = (e_opcode == `OPCODE_BNE) ? (alu_A != alu_B) :
                   (e_opcode == `OPCODE_BEQ) ? (alu_A == alu_B) :
                   (e_opcode == `OPCODE_BLE) ? $signed(alu_A) <= $signed(alu_B) :
                   (e_opcode == `OPCODE_BGT) ? $signed(alu_A) > $signed(alu_B) :
                   (e_opcode == `OPCODE_BGE) ? $signed(alu_A) >= $signed(alu_B) :
                   (e_opcode == `OPCODE_BLT) ? $signed(alu_A) < $signed(alu_B) :
                   (e_opcode == `OPCODE_BEX) ?  (alu_A != 32'b0):
                   (e_opcode == `OPCODE_JAL || e_opcode == `OPCODE_JR ||
                    e_opcode == `OPCODE_J  ) ? 1'b1 :
                   1'b0;

registerff #(1) e_diff_reg (
    .d(e_diff_pc),
    .q(_e_diff_pc),
    .clk(!clock),
    .en(global_enable && !exception_flag && !load_use_stall),
    .clr(reset));

assign add_result = $signed(alu_A) + $signed(alu_B);
assign add_overflow = (($signed(alu_A) > 0 && $signed(alu_B) > 0 && $signed(add_result) < 0) ||
                       ($signed(alu_A) < 0 && $signed(alu_B) < 0 && $signed(add_result) > 0));

assign addi_result = $signed(alu_A) + $signed(e_immediate);
assign addi_overflow = (($signed(alu_A) > 0 && $signed(e_immediate) > 0 && $signed(addi_result) < 0) ||
                        ($signed(alu_A) < 0 && $signed(e_immediate) < 0 && $signed(addi_result) > 0));

assign sub_result = $signed(alu_A) - $signed(alu_B);
assign sub_overflow = (($signed(alu_A) > 0 && $signed(alu_B) < 0 && $signed(sub_result) < 0) ||
                       ($signed(alu_A) < 0 && $signed(alu_B) > 0 && $signed(sub_result) > 0));

assign full_prod = $signed($signed(alu_A) * $signed(alu_B));
assign mul_overflow = (((!(~alu_A[31] ^ ~alu_B[31] ^ ~full_prod[31])) && (|alu_A) && (|alu_B)) ||
                        ((|alu_A) && (|alu_B) && (&(~full_prod[31:0]))) ||
                        (~full_prod[31] && |full_prod[63:33]) ||
                        (full_prod[31] && !(&full_prod[63:32])));

wire [31:0] _div_result;


assign ctrl_div = (!div_ongoing) && ((e_opcode == `OPCODE_RTYPE) && (e_aluop == `ALUOP_DIV));

div slow_div(
    .data_operandA(alu_A), .data_operandB(alu_B),
    .ctrl_DIV(ctrl_div), .clock(clock),
    .data_result(_div_result),
    .data_resultRDY(div_rdy),
    .data_exception()
    );

registerff#(1) div_prog_reg(
    .d(ctrl_div),
    .clk(!clock),
    .en( ctrl_div || div_rdy),
    .clr(reset),
    .q(div_ongoing));

assign global_enable = (!(ctrl_div) && !div_ongoing)
                || (div_ongoing && div_rdy);

//$signed(($signed(alu_A) / $signed(alu_B)))
assign div_result = (alu_B != 0) ?  _div_result : 32'd5;

assign exception = 32'b0;
// (e_opcode == `OPCODE_RTYPE && e_aluop == `ALUOP_ADD && add_overflow) ? 32'd1 :
//                    (e_opcode == `OPCODE_ADDI && addi_overflow) ? 32'd2 :
//                    (e_opcode == `OPCODE_RTYPE && e_aluop == `ALUOP_SUB && sub_overflow) ? 32'd3 :
//                    (e_opcode == `OPCODE_RTYPE && e_aluop == `ALUOP_MUL && mul_overflow) ? 32'd4 :
//                    (e_opcode == `OPCODE_RTYPE && e_aluop == `ALUOP_DIV && (alu_B == 0)) ? 32'd5 :
//                    32'b0;

wire [31:0] multi_result, divi_result;
assign multi_result = $signed(alu_A) * $signed(e_immediate);
divi_result = 32'b0; //TODO


assign e_data_writeReg = (exception_flag == 1'b1) ? exception :
                         (e_opcode == `OPCODE_RTYPE) ? e_rtype_result :
                         (e_opcode == `OPCODE_ADDI) ? addi_result :
                         (e_opcode == `OPCODE_MULTI) ? multi_result :
                         (e_opcode == `OPCODE_DIVI) ? divi_result :
                         (e_opcode == `OPCODE_JAL) ? (e_pc + 1) :
                         (e_opcode == `OPCODE_SETX) ? e_target :
                         32'b0;


assign e_next_pc = (e_opcode == `OPCODE_BNE && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_BLT && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_BEQ && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_BGE && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_BLE && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_BGT && e_diff_pc) ? (e_pc + 1 + e_immediate) :
                   (e_opcode == `OPCODE_JAL || e_opcode == `OPCODE_J) ? e_target :
                   (e_opcode == `OPCODE_JR) ? alu_A :
                   (e_opcode == `OPCODE_BEX && e_diff_pc ) ? e_target :
                   (e_pc + 1);

//sw
assign e_data = (e_opcode == `OPCODE_SW) ? alu_A : 32'b0;
assign e_address_dmem = (e_opcode == `OPCODE_SW) ? (e_immediate + alu_B) :
                        (e_opcode == `OPCODE_LW) ? (e_immediate + alu_A) :
                        32'b0;

assign exception_flag = 1'b0;
assign _exception_flag = (exception != 32'b0);

// always @(posedge clock) begin
//     if (exception != 32'b0 && exception_flag == 1'b0) begin
//         exception_flag = 1'b1;
//     end else if (exception_flag == 1'b1) begin
//         exception_flag = 1'b0;

//     end
// end


// //execute memory
assign _e_opcode = _exception_flag ? `OPCODE_SETX : e_opcode;
assign _e_ctrl_writeEnable = _exception_flag ? 1'b1 : e_ctrl_writeEnable;
assign _e_rd = _exception_flag ? `RSTATUS_REG : e_rd;
assign _e_data_writeReg = _exception_flag ? exception : e_data_writeReg;

registerff #(5) em_opcode_reg (
    .d(_e_opcode),
    .q(m_opcode),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(1) em_cwe_reg (
    .d(_e_ctrl_writeEnable),
    .q(m_ctrl_writeEnable),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(5) em_cwr_reg (
    .d(_e_rd),
    .q(m_rd),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(32) em_dwr_reg (
    .d(_e_data_writeReg),
    .q(_m_data_writeReg),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(32) em_dw_reg (
    .d(e_data),
    .q(m_data),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(32) em_adm_reg (
    .d(e_address_dmem),
    .q(m_address_dmem),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(1) em_wren_reg (
    .d(e_wren),
    .q(m_wren),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
//memory

assign address_dmem = m_address_dmem;
assign data = m_data;
assign wren = m_wren;

//memory writeback
assign m_data_writeReg = (m_opcode == `OPCODE_LW) ? q_dmem : _m_data_writeReg;

registerff #(5) mw_opcode_reg (
    .d(m_opcode),
    .q(w_opcode),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(1) mw_cwe_reg (
    .d(m_ctrl_writeEnable),
    .q(w_ctrl_writeEnable),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(5) mw_cwr_reg (
    .d(m_rd),
    .q(w_rd),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
registerff #(32) mw_dwr_reg (
    .d(m_data_writeReg),
    .q(w_data_writeReg),
    .clk(!clock),
    .en(global_enable),
    .clr(reset));
//writeback
assign ctrl_writeEnable = w_ctrl_writeEnable;
assign ctrl_writeReg = w_rd;
assign data_writeReg = w_data_writeReg;

endmodule



module div(
    input [31:0] data_operandA, data_operandB,
    input ctrl_DIV, clock,
    output [31:0] data_result,
    output data_exception, data_resultRDY
    );




    wire [5:0] counter;
    wire msb_r_before;
    wire msb_r_after;

    wire thirtythree, one;
    //wire thirtytwo = counter[5] & ~counter[4] & ~counter[3] & ~counter[2] & ~counter[1] & ~counter[0];
    assign thirtythree = counter[5] & ~counter[4] & ~counter[3] & ~counter[2] & ~counter[1] & counter[0];
    assign one = ~counter[5] & ~counter[4] & ~counter[3] & ~counter[2] & ~counter[1] & counter[0];
    counter_6bit count_0_to_33(.clk(clock), .clr(ctrl_DIV), .q(counter));

    assign data_resultRDY = thirtythree;
    wire [63:0] _data_wire, shifited_data_wire, summed_data_wire;
    wire [63:0] saved_wire;

    wire [31:0] u_data_operandA, u_data_operandB, final_add_data_wire;


    assign u_data_operandA = data_operandA[31] ?  - $signed(data_operandA) : data_operandA;
    assign u_data_operandB = data_operandB[31] ?  - $signed(data_operandB) : data_operandB;

    registerff #(64) remainder_quotient(.d(summed_data_wire), .clk(clock), .en(1'b1), .clr(1'b0), .q(saved_wire));

    assign _data_wire = one ? {{32{1'b0}}, u_data_operandA} : saved_wire;
    assign msb_r_before = _data_wire[63];
    assign shifited_data_wire =   _data_wire << 1;

    wire [31:0] out_of_adder;
    assign out_of_adder = ~msb_r_before ? $signed(shifited_data_wire[63:32]) - $signed(u_data_operandB) :
                                          $signed(shifited_data_wire[63:32]) + $signed(u_data_operandB);

    assign summed_data_wire = {out_of_adder, shifited_data_wire[31:1], ~out_of_adder[31]};


    assign data_result = data_operandA[31] ^ data_operandB[31] ? -$signed(saved_wire[31:0]) : saved_wire[31:0];

    assign data_exception = |data_operandB ? 1'b0 : 1'b1 ;



endmodule


module counter_6bit (
    input wire clk,
    input wire clr,
    output wire [5:0] q
);

    wire q0, q1, q2, q3, q4, q5;
    wire d0, d1, d2, d3, d4, d5;
    registerff #(1) dff0(.clk(clk), .d(d0), .q(q0), .clr(clr), .en(1'b1));
    registerff #(1) dff1(.clk(clk), .d(d1), .q(q1), .clr(clr), .en(1'b1));
    registerff #(1) dff2(.clk(clk), .d(d2), .q(q2), .clr(clr), .en(1'b1));
    registerff #(1) dff3(.clk(clk), .d(d3), .q(q3), .clr(clr), .en(1'b1));
    registerff #(1) dff4(.clk(clk), .d(d4), .q(q4), .clr(clr), .en(1'b1));
    registerff #(1) dff5(.clk(clk), .d(d5), .q(q5), .clr(clr), .en(1'b1));



    assign d0 = ~q0;
    assign d1 = q0 ^ q1;
    assign d2 = q2 ^ (q0 & q1);
    assign d3 = q3 ^ (q0 & q1 & q2);
    assign d4 = q4 ^ (q0 & q1 & q2 & q3);
    assign d5 = q5 ^ (q0 & q1 & q2 & q3 & q4);


    assign q = {q5, q4, q3, q2, q1, q0};
endmodule





//WARNING THIS DOES NOT HANDLE ALL FLOAT CASES!!!!
//results not always normalized.
module fp_add(
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] result
);
    wire [24:0] mantSum;
    wire signResult;
    wire signA = a[31];
    wire [7:0] expA = a[30:23];
    wire [22:0] fracA = a[22:0];

    wire signB = b[31];
    wire [7:0] expB = b[30:23];
    wire [22:0] fracB = b[22:0];

    wire [24:0] mantA = {1'b1, fracA};
    wire [24:0] mantB = {1'b1, fracB};

    wire expAGreater = (expA > expB);
    wire [7:0] expDiff = expAGreater ? (expA - expB) : (expB - expA);

    wire [24:0] mantA_shifted = expAGreater ? mantA : (mantA >> expDiff);
    wire [24:0] mantB_shifted = expAGreater ? (mantB >> expDiff) : mantB;

    wire [7:0] expMax = expAGreater ? expA : expB;


    wire sameSign = (signA == signB);
    assign mantSum = sameSign ? (mantA_shifted + mantB_shifted)
                              : (mantA_shifted >= mantB_shifted) ? (mantA_shifted - mantB_shifted)
                                                                 : (mantB_shifted - mantA_shifted);

    assign signResult = sameSign ? signA :
                         (mantA_shifted >= mantB_shifted) ? signA : signB;

    wire overflow = mantSum[24];
    wire [7:0] finalExp = overflow ? (expMax + 1) : expMax;
    wire [22:0] finalFrac = overflow ? mantSum[23:1] : mantSum[22:0];

    assign result = {signResult, finalExp, finalFrac};

endmodule


module fp_sub(
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] result
);
    wire [31:0] b_neg = {~b[31], b[30:0]};
    fp_add adder(.a(a), .b(b_neg), .result(result));
endmodule

module fp_mul(
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] result
);

    wire signA = a[31];
    wire [7:0] expA = a[30:23];
    wire [22:0] fracA = a[22:0];

    wire signB = b[31];
    wire [7:0] expB = b[30:23];
    wire [22:0] fracB = b[22:0];

    wire signResult = signA ^ signB;

    wire [23:0] mantA = {1'b1, fracA};
    wire [23:0] mantB = {1'b1, fracB};


    wire [47:0] mantProd = mantA * mantB;


    wire [8:0] expSum = (expA + expB) - 8'd127;


    wire normShift = mantProd[47];
    wire [7:0] finalExp = expSum + (normShift ? 8'd1 : 8'd0);
    wire [22:0] finalFrac = normShift ? mantProd[46:24] : mantProd[45:23];

    assign result = {signResult, finalExp, finalFrac};

endmodule


module fp_div(
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] result
);

    wire signA = a[31];
    wire [7:0] expA = a[30:23];
    wire [22:0] fracA = a[22:0];

    wire signB = b[31];
    wire [7:0] expB = b[30:23];
    wire [22:0] fracB = b[22:0];

    wire signResult = signA ^ signB;

    wire [23:0] mantA = {1'b1, fracA};
    wire [23:0] mantB = {1'b1, fracB};

    wire [8:0] rawExp = (expA - expB) + 8'd127;


    wire [47:0] mantA_shifted = {mantA, 23'b0};
    wire [23:0] mantDiv = mantA_shifted / mantB;


    wire leadingOne = mantDiv[23];
    wire needShift = ~leadingOne;
    wire [7:0] finalExp = needShift ? (rawExp - 1'b1) : rawExp;
    wire [22:0] finalFrac = needShift ? mantDiv[22:0] << 1 : mantDiv[22:0];

    assign result = {signResult, finalExp, finalFrac};

endmodule

module int_to_fp(
    input  [31:0] in_int,
    output [31:0] fp_out
);
    reg sign;
    reg [31:0] magnitude;
    reg [7:0] exponent;
    reg [22:0] fraction;
    reg [31:0] abs_val;
    reg [55:0] shifted;
    integer i;
    integer highest_bit;

    always @(*) begin
        sign = in_int[31];

        if (in_int == 32'h80000000) begin
            abs_val = 32'h80000000;
        end else if (sign) begin
            abs_val = -in_int;
        end else begin
            abs_val = in_int;
        end

        if (abs_val == 0) begin
            exponent = 8'd0;
            fraction = 23'd0;
        end else begin
            highest_bit = -1;
            for (i = 31; i >= 0; i = i - 1) begin
                if (abs_val[i] == 1'b1 && highest_bit == -1) begin
                    highest_bit = i;
                end
            end

            exponent = highest_bit + 127;
            if (exponent > 254) begin
                exponent = 8'hFF;    //NAN /infs
                fraction = 23'h0;
            end else begin
                shifted = abs_val;
                shifted = shifted << (23 - highest_bit);
                fraction = shifted[22:0];
            end
        end
    end
assign fp_out = {sign, exponent, fraction};
endmodule


module fp_to_int(
    input  [31:0] fp_in,
    output reg [31:0] int_out
);

    wire sign    = fp_in[31];
    wire [7:0] exp = fp_in[30:23];
    wire [22:0] frac = fp_in[22:0];

    reg [31:0] result;
    reg [31:0] abs_val;
    integer E;
    reg [47:0] mantissa;

    always @(*) begin
        if (exp == 8'hFF) begin
            if (frac != 0) begin
                abs_val = 32'h7FFFFFFF;
            end else begin
                abs_val = 32'h7FFFFFFF;
            end
        end else if (exp == 8'd0) begin

            if (frac == 0) begin
                abs_val = 32'd0;
            end else begin
                abs_val = 32'd0;
            end
        end else begin
            E = exp - 127;


            mantissa = (1 << 23) | frac;

            if (E > 31) begin

                abs_val = 32'h7FFFFFFF;
            end else if (E >= 23) begin
                abs_val = mantissa << (E - 23);
            end else if (E < 0) begin
                abs_val = 32'd0;
            end else begin
                abs_val = mantissa >> (23 - E);
            end
        end

        if (sign) begin

            if (abs_val == 32'h7FFFFFFF) begin
                int_out = 32'h80000000;
            end else begin
                int_out = -abs_val;
            end
        end else begin
            int_out = abs_val;
        end
    end

endmodule
