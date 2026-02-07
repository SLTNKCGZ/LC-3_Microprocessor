module pc (
    input wire clk,
    input wire reset,
    input wire PCWrite,
    input wire PcSrc,
    input wire is_jal,
    input wire [11:0] addr12,
    input wire [17:0] jump_target,
    output reg [17:0] pc_out
);
    wire [17:0] branch_addr = is_jal ? {{6{addr12[11]}}, addr12} : jump_target;
    wire [17:0] next_pc = PcSrc ? branch_addr : (pc_out + 18'd1);

    always @(posedge clk or posedge reset) begin
        if (reset) pc_out <= 18'd0;
        else if (PCWrite) pc_out <= next_pc;
    end
endmodule
