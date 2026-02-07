module alu (
    input wire [17:0] A,
    input wire [17:0] B,
    input wire [3:0] alu_op,
    output reg [17:0] alu_out,
    output wire zero
);
    assign zero = (alu_out == 18'd0);
    always @(*) begin
        case (alu_op)
            4'b0000: alu_out = A + B;
            4'b0001: alu_out = A - B;
            4'b0010: alu_out = ~(A & B);
            4'b0011: alu_out = ~(A | B);
            4'b0100: alu_out = A >> B[4:0];
            4'b0101: alu_out = $signed(A) >>> B[4:0];
            default: alu_out = 18'b0;
        endcase
    end
endmodule
