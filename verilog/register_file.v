module register_file (
    input wire clk,
    input wire reset,
    input wire reg_write_en,
    input wire [3:0] write_reg,
    input wire [17:0] write_data,
    input wire [3:0] read_reg1,
    input wire [3:0] read_reg2,
    output wire [17:0] read_data1,
    output wire [17:0] read_data2
);

    reg [17:0] registers [15:0];
    integer i;

    assign read_data1 = registers[read_reg1];
    assign read_data2 = registers[read_reg2];

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 16; i = i + 1) begin
                registers[i] <= 18'b0;
            end
        end 
        else if (reg_write_en) begin
            registers[write_reg] <= write_data;
        end
    end

endmodule
