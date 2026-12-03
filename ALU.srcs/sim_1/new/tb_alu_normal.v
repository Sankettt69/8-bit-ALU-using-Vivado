module tb_alu_normal;

    reg  [7:0]  a, b;
    reg  [3:0]  opcode;
    wire [15:0] result;
    wire        zero_flag, carry_flag, overflow_flag, valid_flag;

    // Instantiate DUT
    alu_normal uut (
        .a(a), .b(b), .opcode(opcode),
        .result(result),
        .zero_flag(zero_flag),
        .carry_flag(carry_flag),
        .overflow_flag(overflow_flag),
        .valid_flag(valid_flag)
    );

    task check;
        input [15:0]  expected;
        input [63:0]  op_name;
        begin
            #10;
            if (result === expected)
                $display("PASS | %s | a=%3d b=%3d | result=%5d | Z=%b C=%b V=%b Valid=%b",
                    op_name, a, b, result,
                    zero_flag, carry_flag, overflow_flag, valid_flag);
            else
                $display("FAIL | %s | a=%3d b=%3d | got=%5d  expected=%5d",
                    op_name, a, b, result, expected);
        end
    endtask

    initial begin
        $display("=========== 8-bit Normal ALU Testbench ===========");

        // ---- ADD ----
        a=8'd100;  b=8'd50;   opcode=4'b0000; check(16'd150,      "ADD ");
        a=8'd200;  b=8'd100;  opcode=4'b0000; check(16'd44,       "ADD_carry"); // 300 mod 256
        a=8'd0;    b=8'd0;    opcode=4'b0000; check(16'd0,        "ADD_zero");

        // ---- SUB ----
        a=8'd100;  b=8'd40;   opcode=4'b0001; check(16'd60,       "SUB ");
        a=8'd10;   b=8'd20;   opcode=4'b0001; check(16'd246,      "SUB_borrow"); // wraps

        // ---- MUL ----
        a=8'd12;   b=8'd12;   opcode=4'b0010; check(16'd144,      "MUL ");
        a=8'd255;  b=8'd255;  opcode=4'b0010; check(16'd65025,    "MUL_max");
        a=8'd0;    b=8'd99;   opcode=4'b0010; check(16'd0,        "MUL_zero");

        // ---- DIV ----
        a=8'd100;  b=8'd5;    opcode=4'b0011; check({8'd20, 8'd0},  "DIV ");
        a=8'd101;  b=8'd5;    opcode=4'b0011; check({8'd20, 8'd1},  "DIV_rem");
        a=8'd7;    b=8'd3;    opcode=4'b0011; check({8'd2,  8'd1},  "DIV_rem2");
        // div by zero
        a=8'd50;   b=8'd0;    opcode=4'b0011;
        #10;
        if (valid_flag == 1'b0)
            $display("PASS | DIV_zero | div-by-zero correctly flagged");
        else
            $display("FAIL | DIV_zero | valid_flag should be 0");

        // ---- LOGIC ----
        a=8'hF0;   b=8'hAA;   opcode=4'b0100; check(16'h00A0,    "AND ");
        a=8'hF0;   b=8'hAA;   opcode=4'b0101; check(16'h00FA,    "OR  ");
        a=8'hF0;   b=8'hAA;   opcode=4'b0110; check(16'h005A,    "XOR ");
        a=8'hF0;   b=8'hAA;   opcode=4'b0111; check(16'h00A5,    "XNOR");
        a=8'hF0;   b=8'hxx;   opcode=4'b1000; check(16'h000F,    "NOT ");
        a=8'hF0;   b=8'hAA;   opcode=4'b1001; check(16'h005F,    "NAND");
        a=8'hF0;   b=8'hAA;   opcode=4'b1010; check(16'h0005,    "NOR ");

        // ---- SHIFT ----
        a=8'b00001010; b=8'hxx; opcode=4'b1101; check(16'h0014,  "SHL ");
        a=8'b10000001; b=8'hxx; opcode=4'b1101; check(16'h0002,  "SHL_msb"); // MSB out→carry
        a=8'b00001010; b=8'hxx; opcode=4'b1110; check(16'h0005,  "SHR ");
        a=8'b00000001; b=8'hxx; opcode=4'b1110; check(16'h0000,  "SHR_lsb"); // LSB out→carry

        // ---- PASS ----
        a=8'hAB;   b=8'hxx;   opcode=4'b1111; check(16'h00AB,    "PASS");

        // ---- ZERO FLAG check ----
        a=8'd0;    b=8'd0;    opcode=4'b0100;  // AND of zeros
        #10;
        if (zero_flag == 1'b1)
            $display("PASS | ZERO_FLAG | correctly set when result is 0");
        else
            $display("FAIL | ZERO_FLAG | should be 1");

        $display("===================================================");
        $finish;
    end

endmodule