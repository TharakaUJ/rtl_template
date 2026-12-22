`timescale 1ns/1ps

module tb_counter;
    localparam int WIDTH = 4;

    logic             clk = 0;
    logic             rst_n = 0;
    logic             en = 0;
    logic             clr = 0;
    logic [WIDTH-1:0] count;
    logic [WIDTH-1:0] expected = '0;
    int               errors = 0;

    counter #(.WIDTH(WIDTH)) dut (.*);

    always #5 clk = ~clk;

    // Waves: make passes +dumpfile=<path> unless waves are off
    string dumpfile;
    initial if ($value$plusargs("dumpfile=%s", dumpfile)) begin
        $dumpfile(dumpfile);
        $dumpvars(0, tb_counter);
    end

    // Reference model, checked every cycle
    always @(posedge clk) begin
        if (rst_n) begin
            if (count !== expected) begin
                $display("ERROR t=%0t: count=%0d expected=%0d", $time, count, expected);
                errors++;
            end
            if (clr)     expected <= '0;
            else if (en) expected <= expected + 1'b1;
        end
    end

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;

        en = 1;
        repeat (20) @(negedge clk);   // wraps past 15
        en = 0;
        repeat (3) @(negedge clk);
        clr = 1;
        @(negedge clk);
        clr = 0;
        en  = 1;
        repeat (5) @(negedge clk);

        if (errors == 0) $display("TEST PASSED");
        else $fatal(1, "TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
