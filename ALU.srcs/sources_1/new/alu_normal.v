module alu_normal (
    input      [7:0]  a,
    input      [7:0]  b,
    input      [3:0]  opcode,
    output reg [15:0] result,
    output reg        zero_flag,
    output reg        carry_flag,
    output reg        overflow_flag,
    output reg        valid_flag      // goes 0 on div-by-zero
);

    // --- Multiplier ---
    wire [15:0] mul_result;
    array_mult_8x8 multiplier (
        .a(a), .b(b),
        .result(mul_result)
    );

    // --- Divider ---
    wire [7:0] div_quotient;
    wire [7:0] div_remainder;
    restoring_div_8 divider (
        .dividend (a),
        .divisor  (b),
        .quotient (div_quotient),
        .remainder(div_remainder)
    );

    // --- ADD/SUB with carry detection ---
    wire [8:0] add_full = {1'b0, a} + {1'b0, b};
    wire [8:0] sub_full = {1'b0, a} - {1'b0, b};

    always @(*) begin

        // Default all outputs
        result        = 16'b0;
        zero_flag     = 1'b0;
        carry_flag    = 1'b0;
        overflow_flag = 1'b0;
        valid_flag    = 1'b1;

        case (opcode)

            // -------- ARITHMETIC --------

            4'b0000: begin  // ADD
                result        = {8'b0, add_full[7:0]};
                carry_flag    = add_full[8];
                overflow_flag = (~a[7] & ~b[7] & result[7]) |
                                ( a[7] &  b[7] & ~result[7]);
            end

            4'b0001: begin  // SUB  (A + ~B + 1)
                result        = {8'b0, sub_full[7:0]};
                carry_flag    = sub_full[8];   // borrow
                overflow_flag = (~a[7] &  b[7] & result[7]) |
                                ( a[7] & ~b[7] & ~result[7]);
            end

            4'b0010: begin  // MUL
                result = mul_result;
            end

            4'b0011: begin  // DIV
                if (b == 8'b0) begin
                    valid_flag = 1'b0;
                    result     = 16'hFFFF;
                end else begin
                    // upper 8 = quotient, lower 8 = remainder
                    result = {div_quotient, div_remainder};
                end
            end

            // -------- LOGIC --------

            4'b0100: begin  // AND
                result = {8'b0, a & b};
            end

            4'b0101: begin  // OR
                result = {8'b0, a | b};
            end

            4'b0110: begin  // XOR
                result = {8'b0, a ^ b};
            end

            4'b0111: begin  // XNOR
                result = {8'b0, ~(a ^ b)};
            end

            4'b1000: begin  // NOT  (on A only)
                result = {8'b0, ~a};
            end

            4'b1001: begin  // NAND
                result = {8'b0, ~(a & b)};
            end

            4'b1010: begin  // NOR
                result = {8'b0, ~(a | b)};
            end

            // 1011, 1100 unused - result stays 0

            // -------- SHIFT / TRANSFER --------

            4'b1101: begin  // SHL
                result     = {8'b0, a << 1};
                carry_flag = a[7];
            end

            4'b1110: begin  // SHR
                result     = {8'b0, a >> 1};
                carry_flag = a[0];
            end

            4'b1111: begin  // PASS A
                result = {8'b0, a};
            end

            default: begin
                result = 16'b0;
            end

        endcase

        zero_flag = (result == 16'b0);
    end

endmodule