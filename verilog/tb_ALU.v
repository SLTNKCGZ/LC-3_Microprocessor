module tb_ALU;

reg  [7:0] A;
reg  [7:0] B;
reg  [2:0] ALUop;
wire [7:0] Result;
wire ZeroFlag;

// DUT (Device Under Test)
ALU dut (
    .A(A),
    .B(B),
    .ALUop(ALUop),
    .Result(Result),
    .ZeroFlag(ZeroFlag)
);

initial begin
    // ADD
    A = 8'd10; B = 8'd5; ALUop = 3'b000;
    #10;

    // SUB (ZeroFlag = 1)
    A = 8'd5; B = 8'd5; ALUop = 3'b001;
    #10;

    // AND
    A = 8'b10101010; B = 8'b11001100; ALUop = 3'b010;
    #10;

    // OR
    A = 8'b10101010; B = 8'b11001100; ALUop = 3'b011;
    #10;

    // XOR
    A = 8'b11110000; B = 8'b11110000; ALUop = 3'b100;
    #10;

    // SHL
    A = 8'b00001111; B = 8'b00000000; ALUop = 3'b101;
    #10;

    // SHR
    A = 8'b11110000; B = 8'b00000000; ALUop = 3'b110;
    #10;

    $stop;
end

endmodule

