module instruction_parts (
    input wire [17:0] instruction,
    output wire [3:0] opcode,
    output wire is_imm,
    output wire [3:0] src1_dst_reg1,
    output wire [4:0] imm5,
    output wire [8:0] imm9_addr9,
    output wire [3:0] src1_reg2,
    output wire [11:0] addr12_offset12,
    output wire [3:0] src2_reg3
);
    assign opcode = instruction[17:14];
    assign is_imm = instruction[13];
    assign src1_dst_reg1 = instruction[12:9];
    assign imm5 = instruction[4:0];
    assign imm9_addr9 = instruction[8:0];
    assign src1_reg2 = instruction[3:0];
    assign addr12_offset12 = instruction[11:0];
    assign src2_reg3 = instruction[3:0];
endmodule
