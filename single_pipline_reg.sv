module single_stage_pipl_reg (
    input        clk,
    input        rst,

    input        in_valid,
    output reg   in_ready,
    input [15:0] in_wdata,

    output reg        out_valid,
    input             out_ready,
    output reg [15:0] out_rdata
);

    // internal storage (1-stage pipeline)
    reg full;   

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            full      <= 1'b0;
            out_valid <= 1'b0;
            out_rdata <= 16'b0;
        end
        else begin
            // CASE 1: input and output handshake together
            if (in_valid && in_ready && out_ready && out_valid) begin
                out_rdata <= in_wdata; // replace old data
                full      <= 1'b1;
                out_valid <= 1'b1;
            end

            // CASE 2: only input handshake
            else if (in_valid && in_ready) begin
                out_rdata <= in_wdata; // store data
                full      <= 1'b1;
                out_valid <= 1'b1;
            end

            // CASE 3: only output handshake
            else if (out_valid && out_ready) begin
                full      <= 1'b0;
                out_valid <= 1'b0;
            end
        end
    end

    // ready logic
    always @(*) begin
        if (full && !out_ready)
            in_ready = 1'b0;
        else
            in_ready = 1'b1;
    end

endmodule
