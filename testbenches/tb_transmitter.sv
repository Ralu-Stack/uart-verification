module tb_transmitter;

    localparam CLKS_PER_BIT = 8;    // short so test runs fast

    logic       clk = 0;
    logic       rst_n = 0;
    logic       start = 0;
    logic [7:0] data = 0;
    logic       tx, busy;

    logic [7:0] received;
    int errors = 0;

    always #5 clk = ~clk;

    transmitter #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk), .rst_n(rst_n), .start(start),
        .data(data), .tx(tx), .busy(busy)
    );

    task sendAndCheck(input logic [7:0] value);
        
        @(negedge clk);
        data = value;
        start = 1;
        @(negedge clk);
        start = 0;

        repeat(CLKS_PER_BIT / 2) @(negedge clk);
        if(tx !== 0) begin
            errors++;
            $display("FAIL %h: bad start bit", value);
        end

        for(int i = 0; i < 8; i++) begin
            repeat(CLKS_PER_BIT) @(negedge clk);
            received[i] = tx;
        end

        repeat(CLKS_PER_BIT) @(negedge clk);
        if(tx !== 1) begin
            errors++;
            $display("FAIL %h: bad stop bit", value);
        end

        if(received !== value) begin
            errors++;
            $display("FAIL: sent %h, got %h", value, received);
        end

        wait(!busy);
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1;

        for(int i = 0; i<256; i++)
            sendAndCheck(i[7:0]);

        if(errors == 0) $display("PASS: all 256 bytes correct");
        else $display("%0d errors", errors);
        $finish;
    end

endmodule

