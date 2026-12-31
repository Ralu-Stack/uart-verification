module tb_uart;

    parameter CLKS_PER_BIT = 16; 

    logic clk = 0;
    logic rst_n = 0;
    logic start = 0;
    logic [7:0] sent = 0;    // byte going in
    logic [7:0] got;         // byte coming out
    logic line;              // wire from tx to rx
    logic busy, valid, error;
    int errors = 0;
    logic pull_low = 0;

    always #5 clk = ~clk;

    transmitter #(.CLKS_PER_BIT(CLKS_PER_BIT)) sender (
        .clk(clk), .rst_n(rst_n), .start(start), .data(sent),
        .tx(line), .busy(busy)
    );

    receiver #(.CLKS_PER_BIT(CLKS_PER_BIT)) listener (
        .clk(clk), .rst_n(rst_n), .rx(line && !pull_low),
        .data(got), .valid(valid), .error(error)
    );

    task sendAndCheck(input logic [7:0] value);
        // send byte
        @(negedge clk);
        sent = value;
        start = 1;
        @(negedge clk);
        start = 0;

        // wait for receiver to answer
        wait(valid || error);

        // check
        if(error || got !== value) begin
            errors++;
            $display("FAIL: sent %h, got %h", value, got);
        end

        // let the transmitter finish the stop bit
        wait(!busy);
    endtask

        // a short dip on the wire should be ignored
    task checkNoise();
        @(negedge clk);
        pull_low = 1;
        repeat(3) @(negedge clk);
        pull_low = 0;

        repeat(12 * CLKS_PER_BIT) begin
            @(negedge clk);
            if(valid || error) begin
                errors++;
                $display("FAIL: noise was treated as a byte");
            end
        end
    endtask

    // a byte with a 0 stop bit should give an error
    task checkBadStop();
        @(negedge clk);
        sent = 8'h55;
        start = 1;
        @(negedge clk);
        start = 0;

        repeat(9 * CLKS_PER_BIT) @(negedge clk);   // skip the start bit and 8 data bits
        pull_low = 1;                              // ruin the stop bit
        wait(valid || error);
        if(!error) begin
            errors++;
            $display("FAIL: bad stop bit was not caught");
        end
        pull_low = 0;
        wait(!busy);
    endtask


    initial begin
        repeat(3) @(negedge clk);
        rst_n = 1;

        for(int i = 0; i < 256; i++) sendAndCheck(i[7:0]);

        checkNoise();
        checkBadStop();
        sendAndCheck(8'h43);    // does it still work after that?

        if(errors == 0) $display("PASS: all 256 bytes, noise, and bad stop bit");
        else $display("%0d errors", errors);
        $finish;
    end

    // stop if receiver never answers
    initial begin
        #1000000;
        $display("FAIL: timed out");
        $finish;
    end

endmodule
