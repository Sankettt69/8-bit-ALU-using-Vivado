(* use_dsp = "no" *)
module array_mult_8x8 (
    input  [7:0]  a,
    input  [7:0]  b,
    output [15:0] result
);
    wire [15:0] pp0 = b[0] ? {8'b0, a}       : 16'b0;
    wire [15:0] pp1 = b[1] ? {7'b0, a, 1'b0} : 16'b0;
    wire [15:0] pp2 = b[2] ? {6'b0, a, 2'b0} : 16'b0;
    wire [15:0] pp3 = b[3] ? {5'b0, a, 3'b0} : 16'b0;
    wire [15:0] pp4 = b[4] ? {4'b0, a, 4'b0} : 16'b0;
    wire [15:0] pp5 = b[5] ? {3'b0, a, 5'b0} : 16'b0;
    wire [15:0] pp6 = b[6] ? {2'b0, a, 6'b0} : 16'b0;
    wire [15:0] pp7 = b[7] ? {1'b0, a, 7'b0} : 16'b0;

    wire [15:0] s1 = pp0 + pp1;
    wire [15:0] s2 = s1  + pp2;
    wire [15:0] s3 = s2  + pp3;
    wire [15:0] s4 = s3  + pp4;
    wire [15:0] s5 = s4  + pp5;
    wire [15:0] s6 = s5  + pp6;

    assign result  = s6  + pp7;

endmodule