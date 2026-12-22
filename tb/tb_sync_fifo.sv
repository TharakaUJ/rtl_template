`timescale 1ns/1ps

module tb_sync_fifo;
    localparam int WIDTH = 8;
    localparam int DEPTH = 8;

    logic             clk = 0;
    logic             rst_n = 0;
    logic             wr_en = 0;
    logic [WIDTH-1:0] wr_data = '0;
    logic             rd_en = 0;
    logic [WIDTH-1:0] rd_data;
    logic             full, empty;

    logic [WIDTH-1:0] model [$];   // reference queue
    int               errors = 0;

    sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (.*);

    always #5 clk = ~clk;

    string dumpfile;
    initial if ($value$plusargs("dumpfile=%s", dumpfile)) begin
        $dumpfile(dumpfile);
        $dumpvars(0, tb_sync_fifo);
    end

    task automatic check(string what, logic got, logic exp);
        if (got !== exp) begin
            $display("ERROR t=%0t: %s=%0b expected %0b", $time, what, got, exp);
            errors++;
        end
    endtask

    // Compare flags and data with the model, then update the model on the clock edge
    always @(posedge clk) begin
        if (rst_n) begin
            check("empty", empty, model.size() == 0);
            check("full",  full,  model.size() == DEPTH);
            if (rd_en && model.size() > 0) begin
                if (rd_data !== model[0]) begin
                    $display("ERROR t=%0t: rd_data=%0h expected %0h", $time, rd_data, model[0]);
                    errors++;
                end
                void'(model.pop_front());
            end
            if (wr_en && !full) model.push_back(wr_data);
        end
    end

    initial begin
        repeat (2) @(negedge clk);
        rst_n = 1;

        // Fill past full, then drain past empty
        for (int i = 0; i < DEPTH + 2; i++) begin
            wr_en = 1; wr_data = WIDTH'(i + 8'h10);
            @(negedge clk);
        end
        wr_en = 0;
        rd_en = 1;
        repeat (DEPTH + 2) @(negedge clk);
        rd_en = 0;

        // Random traffic
        repeat (500) begin
            wr_en   = 1'($urandom);
            rd_en   = 1'($urandom);
            wr_data = WIDTH'($urandom);
            @(negedge clk);
        end

        if (errors == 0) $display("TEST PASSED");
        else $fatal(1, "TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
