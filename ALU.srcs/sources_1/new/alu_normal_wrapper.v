module alu_normal_wrapper (
    input        clk,
    input        rst,
    input  [7:0] a_in,
    input  [7:0] b_in,
    input  [3:0] opcode_in,
    output reg [15:0] result_out,
    output reg        zero_out,
    output reg        carry_out,
    output reg        overflow_out,
    output reg        valid_out
);
    reg [7:0] a_reg, b_reg;
    reg [3:0] opcode_reg;

    wire [15:0] result_w;
    wire        zero_w, carry_w, overflow_w, valid_w;

    alu_normal alu (
        .a(a_reg),
        .b(b_reg),
        .opcode(opcode_reg),
        .result(result_w),
        .zero_flag(zero_w),
        .carry_flag(carry_w),
        .overflow_flag(overflow_w),
        .valid_flag(valid_w)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            a_reg      <= 8'b0;
            b_reg      <= 8'b0;
            opcode_reg <= 4'b0;
        end else begin
            a_reg      <= a_in;
            b_reg      <= b_in;
            opcode_reg <= opcode_in;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            result_out   <= 16'b0;
            zero_out     <= 1'b0;
            carry_out    <= 1'b0;
            overflow_out <= 1'b0;
            valid_out    <= 1'b1;
        end else begin
            result_out   <= result_w;
            zero_out     <= zero_w;
            carry_out    <= carry_w;
            overflow_out <= overflow_w;
            valid_out    <= valid_w;
        end
    end

endmodule