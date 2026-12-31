module transmitter #(parameter CLKS_PER_BIT = 434)(
    input logic clk,
    input logic rst_n,
    input logic start,  // 1 for one cycle to send byte
    input logic [7:0] data, // byte to send
    output logic tx,    // the wire
    output logic busy  // 1 on send
);

    enum int unsigned {IDLE, START, DATA, STOP} cs, ns;

    logic [7:0] dataReg;
    logic [2:0] bitidx;
    logic tick;

    assign busy = (cs != IDLE);

    bit_timer #(.CLKS_PER_BIT(CLKS_PER_BIT)) timer (
        .clk(clk), .rst_n(rst_n), .run(busy), .tick(tick)
    );

    always_comb begin
        ns = cs;
        case(cs)
        IDLE: if(start) ns = START;
        START: if(tick) ns = DATA;
        DATA: if(tick && bitidx == 3'b111) ns = STOP;
        STOP: if(tick) ns = IDLE;
        default: ns = IDLE;
        endcase
    end

    always_comb begin
        case(cs)
        START: tx = 0;
        DATA: tx = dataReg[bitidx];
        default: tx = 1;
        endcase
    end

    always_ff @(posedge clk) begin
        if(!rst_n) begin
            cs <= IDLE;
            dataReg <= 0;
            bitidx <= 0;
        end else begin
            cs <= ns;
            if(cs == IDLE && start) begin
                dataReg <= data;
                bitidx <= 0;
            end else if(cs == DATA && tick)
                bitidx <= bitidx + 1;
        end
    end

endmodule
