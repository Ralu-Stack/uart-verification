module bit_timer #(parameter CLKS_PER_BIT = 434)(
    input logic clk,
    input logic rst_n,
    input logic run,
    output logic tick
);

    logic [8:0] count;

    always_ff @(posedge clk) begin
        if(!rst_n) count <= 0;
        else if(!run) count <= 0;
        else if(count == CLKS_PER_BIT - 1) count <= 0; // last cycle is 433
        else count <= count + 1;
    end

    assign tick = run && (count == CLKS_PER_BIT - 1);

endmodule