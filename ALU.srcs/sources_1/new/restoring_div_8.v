module restoring_div_8 (
    input  [7:0] dividend,
    input  [7:0] divisor,
    output [7:0] quotient,
    output [7:0] remainder
);
    reg [7:0]  quot_reg;
    reg [15:0] partial;
    integer    i;

    always @(*) begin
        quot_reg = 8'b0;
        partial  = 16'b0;

        if (divisor == 8'b0) begin
            quot_reg = 8'hFF;   // div by zero error indicator
        end else begin
            partial[7:0] = dividend;

            for (i = 7; i >= 0; i = i - 1) begin
                partial = partial << 1;

                if (partial[15:8] >= {8'b0, divisor}) begin
                    partial[15:8] = partial[15:8] - divisor;
                    quot_reg[i]   = 1'b1;
                end else begin
                    quot_reg[i]   = 1'b0;
                end
            end
        end
    end

    assign quotient  = quot_reg;
    assign remainder = partial[15:8];

endmodule