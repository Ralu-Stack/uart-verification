module receiver #(parameter CLKS_PER_BIT = 434)(
    input logic clk,
    input logic rst_n,
    input logic rx, // wire
    output logic [7:0] data,
    output logic valid, // 1 for a cycle that a good byte arrives
    output logic error  // 1 for one cycle if the stop bit was wrong
);

    enum int unsigned {IDLE, START, DATA, STOP} cs, ns;

    logic rx1, rx2;
    logic [8:0] count;
    logic [2:0] bitidx;
    logic half, full;

    assign half = (count == CLKS_PER_BIT/2 - 1);
    assign full = (count == CLKS_PER_BIT - 1);

    always_comb begin
        ns = cs;
        case(cs)
        IDLE: if(rx2 == 0) ns = START;
        START: if(half) begin
            if(rx2 == 0) ns = DATA;   // still 0, real start bit
            else ns = IDLE;           // back to 1, just noise
        end
        DATA: if(full && bitidx == 3'b111) ns = STOP;
        STOP: if(full) ns = IDLE;
        default: ns = IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if(!rst_n) begin
            cs <= IDLE;
            rx1 <= 1;
            rx2 <= 1;
            count <= 0;
            bitidx <= 0;
            data <= 0;
            valid <= 0;
            error <= 0;
        end else begin
            cs <= ns;
            rx1 <= rx;
            rx2 <= rx1;

            // restart the count every time we look at the wire
            if(cs == IDLE || (cs == START && half) || full) count <= 0;
            else count <= count + 1;

            if(cs == IDLE) bitidx <= 0;
            else if(cs == DATA && full) begin
                data[bitidx] <= rx2;
                bitidx <= bitidx + 1;
            end

            // check the stop bit
            valid <= (cs == STOP && full && rx2 == 1);
            error <= (cs == STOP && full && rx2 == 0);
        end
    end

endmodule