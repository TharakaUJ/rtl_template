`timescale 1ns/1ps

module tb___TEST__;
    logic clk = 0;
    logic rst_n = 0;
    int   errors = 0;

    __TOP__ dut (.*);

    always #5 clk = ~clk;

    // Waves: make passes +dumpfile=<path> unless waves are off
    string dumpfile;
    initial if ($value$plusargs("dumpfile=%s", dumpfile)) begin
        $dumpfile(dumpfile);
        $dumpvars(0, tb___TEST__);
    end

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;

        $fatal(1, "TODO: replace this line: drive inputs, count mismatches in errors");

        if (errors == 0) $display("TEST PASSED");
        else $fatal(1, "TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
