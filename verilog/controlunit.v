module control_unit (
    input wire clk,
    input wire reset,
    input wire [3:0] opcode,
    input wire zero,
    input wire is_imm,
    output wire PcSrc, PCWrite, IRWrite, is_jal, MemWrite, WE, MemRead, AddrSrc,
    output reg [2:0] MemToReg,
    output reg [1:0] RegDst, ALUSrcB,
    output reg [3:0] ALU_op,
    output reg [1:0] read_reg_1, read_reg_2
);
    reg [4:0] state;
    always @(posedge clk or posedge reset) begin
        if (reset) state <= 5'd0;
        else begin
            case (state)
                5'd0: state <= 5'd1;
                5'd1: begin
                    case (opcode)
                        4'b0000, 4'b0001, 4'b0010, 4'b0011, 4'b0100, 4'b0101: state <= 5'd2;
                        4'b1011: state <= 5'd4;
                        4'b1000: state <= 5'd6;
                        4'b1001: state <= 5'd8;
                        4'b0110: state <= 5'd9;
                        4'b0111: state <= 5'd10;
                        4'b1010: state <= 5'd12;
                        4'b1101: state <= 5'd13;
                        4'b1100: state <= 5'd15;
                        default: state <= 5'd0;
                    endcase
                end
                5'd2: state <= 5'd3;
                5'd4: state <= zero ? 5'd5 : 5'd0;
                5'd6: state <= 5'd7;
                5'd10: state <= 5'd11;
                5'd13: state <= 5'd14;
                5'd15: state <= 5'd16;
                5'd16: state <= 5'd17;
                default: state <= 5'd0;
            endcase
        end
    end

    assign PcSrc = (state == 5'd9) | (state == 5'd10);
    assign PCWrite = (state == 5'd0) | (state == 5'd9) | (state == 5'd10);
    assign IRWrite = (state == 5'd0);
    assign is_jal = (state == 5'd10);
    assign MemWrite = (state == 5'd8) | (state == 5'd13);
    assign WE = (state == 5'd3) | (state == 5'd5) | (state == 5'd7) | (state == 5'd11) | (state == 5'd12) | (state == 5'd14) | (state == 5'd17);
    assign MemRead = (state == 5'd6) | (state == 5'd16);
    assign AddrSrc = (state == 5'd13) | (state == 5'd16);

    always @(*) begin
        case (state)
            5'd3: MemToReg = 3'b000; 
            5'd7, 5'd17: MemToReg = 3'b001;
            5'd11: MemToReg = 3'b010; 
            5'd12: MemToReg = 3'b011;
            5'd5: MemToReg = 3'b100; 
            default: MemToReg = 3'b000;
        endcase
        case (state)
            5'd5: RegDst = 2'b01; 
            5'd11: RegDst = 2'b11;
            5'd14, 5'd15: RegDst = 2'b10; 
            default: RegDst = 2'b00;
        endcase
        case (state)
            5'd2: ALUSrcB = is_imm ? 2'b01 : 2'b00;
            5'd4: ALUSrcB = 2'b11; 
            5'd14, 5'd15: ALUSrcB = 2'b10;
            default: ALUSrcB = 2'b00;
        endcase
        case (state)
            5'd2: ALU_op = opcode;
            5'd4, 5'd14: ALU_op = 4'b0001;
            default: ALU_op = 4'b0000;
        endcase
        case (state)
            5'd1, 5'd4: {read_reg_1, read_reg_2} = 4'b0101;
            5'd8: {read_reg_1, read_reg_2} = 4'b0001;
            5'd13, 5'd14, 5'd15, 5'd16: {read_reg_1, read_reg_2} = 4'b1001;
            default: {read_reg_1, read_reg_2} = 4'b0000;
        endcase
    end
endmodule
