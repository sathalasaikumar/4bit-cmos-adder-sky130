`timescale 1ns/1ps
// Directed tests + exhaustive test (all 512 input combinations)
module tb_four_bit_adder;
    reg  [3:0] A, B;
    reg        Cin;
    wire [3:0] Sum;
    wire       Cout;
    reg  [4:0] expected;
    integer    i, errors = 0;

    four_bit_adder uut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));

    task check(input [3:0] a, input [3:0] b, input c);
        begin
            A = a; B = b; Cin = c; #10;
            expected = a + b + c;
            if ({Cout, Sum} !== expected) begin
                errors = errors + 1;
                $display("FAIL: %d + %d + %b = {Cout,Sum}=%b (expected %b)", a, b, c, {Cout, Sum}, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("adder.vcd");
        $dumpvars(0, tb_four_bit_adder);

        // Directed cases (waveform-friendly)
        check(4'd1,  4'd3,  1'b0);   // 4,  Cout=0
        check(4'd5,  4'd6,  1'b1);   // 12, Cout=0
        check(4'd15, 4'd15, 1'b0);   // 30 -> Sum=1110, Cout=1
        check(4'd0,  4'd0,  1'b0);   // 0,  Cout=0
        check(4'd15, 4'd15, 1'b1);   // 31 -> Sum=1111, Cout=1

        // Exhaustive: every A, B, Cin
        for (i = 0; i < 512; i = i + 1)
            check(i[8:5], i[4:1], i[0]);

        if (errors == 0) $display("ALL TESTS PASSED (5 directed + 512 exhaustive)");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
