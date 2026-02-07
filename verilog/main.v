module main (input wire clk, input wire reset);
    wire [17:0] pc_out, instruction, read_data1, read_data2, alu_out, dr_out;
    wire [3:0] opcode, src1_dst_reg1, src1_reg2, src2_reg3, alu_op_sig, write_reg_idx;
    wire [11:0] addr12; wire [8:0] imm9; wire [4:0] imm5;
    wire zero, PCWrite, PcSrc, IRWrite, is_jal, WE, MemWrite, MemRead, AddrSrc;
    wire [2:0] MemToReg; wire [1:0] RegDst, ALUSrcB;
    wire [1:0] r1_sel, r2_sel;

    reg [17:0] instr_mem [1023:0];
    reg [17:0] data_mem [1023:0];
    reg [17:0] IR, DR, ALUOut;

    pc PC_U (.clk(clk), .reset(reset), .PCWrite(PCWrite), .PcSrc(PcSrc), .is_jal(is_jal), .addr12(addr12), .jump_target(read_data1), .pc_out(pc_out));
    
    assign instruction = instr_mem[pc_out[9:0]];
    always @(posedge clk) if (IRWrite) IR <= instruction;

    instruction_parts IP (.instruction(IR), .opcode(opcode), .is_imm(is_imm), .src1_dst_reg1(src1_dst_reg1), .imm5(imm5), .imm9_addr9(imm9), .src1_reg2(src1_reg2), .addr12_offset12(addr12), .src2_reg3(src2_reg3));

    control_unit CU (.clk(clk), .reset(reset), .opcode(opcode), .zero(zero), .is_imm(is_imm), .PcSrc(PcSrc), .PCWrite(PCWrite), .IRWrite(IRWrite), .is_jal(is_jal), .MemWrite(MemWrite), .WE(WE), .MemRead(MemRead), .AddrSrc(AddrSrc), .MemToReg(MemToReg), .RegDst(RegDst), .ALUSrcB(ALUSrcB), .ALU_op(alu_op_sig), .read_reg_1(r1_sel), .read_reg_2(r2_sel));

    assign write_reg_idx = (RegDst == 2'b00) ? src1_dst_reg1 : (RegDst == 2'b01) ? src1_reg2 : (RegDst == 2'b10) ? 4'd14 : 4'd15;
    
    wire [17:0] w_data = (MemToReg == 3'b000) ? ALUOut : (MemToReg == 3'b001) ? dr_out : (MemToReg == 3'b010) ? pc_out : (MemToReg == 3'b011) ? {imm9, 9'b0} : (MemToReg == 3'b100) ? read_data2 : 18'd0;

    wire [3:0] r_idx1 = (r1_sel == 2'b01) ? src1_dst_reg1 : (r1_sel == 2'b10) ? 4'd14 : src1_reg2;
    wire [3:0] r_idx2 = (r2_sel == 2'b01) ? src1_dst_reg1 : src2_reg3;

    register_file RF (.clk(clk), .reset(reset), .reg_write_en(WE), .write_reg(write_reg_idx), .write_data(w_data), .read_reg1(r_idx1), .read_reg2(r_idx2), .read_data1(read_data1), .read_data2(read_data2));

    wire [17:0] alu_b = (ALUSrcB == 2'b00) ? read_data2 : (ALUSrcB == 2'b01) ? {{13{imm5[4]}}, imm5} : (ALUSrcB == 2'b10) ? 18'd1 : 18'd0;
    
    alu ALU_U (.A(read_data1), .B(alu_b), .alu_op(alu_op_sig), .alu_out(alu_out), .zero(zero));
    
    always @(posedge clk) ALUOut <= alu_out;

    wire [9:0] m_addr = AddrSrc ? ALUOut[9:0] : imm9[9:0];
    always @(posedge clk) if (MemWrite) data_mem[m_addr] <= read_data2;
    always @(posedge clk) if (MemRead) DR <= data_mem[m_addr];
    assign dr_out = DR;
endmodule
