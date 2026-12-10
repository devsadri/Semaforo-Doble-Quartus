module df (
    input      clk_i,   // PIN_P11 (50 MHz)
    input      rstn_i,  // PIN_A7 (reset)
    output reg clk_o    // Periodo de 5 segundos (2.5s en alto, 2.5s en bajo)
);

    reg [31:0] cuenta;

    always @(posedge clk_i or negedge rstn_i) begin
        if (!rstn_i) begin
            cuenta <= 32'd0;
            clk_o  <= 1'b1;
        end else begin
            // 125,000,000 ciclos a 50 MHz = 2.5 segundos por semiperiodo (5s periodo total)
            if (cuenta == 32'd124_999_999) begin
                cuenta <= 32'd0;
                clk_o  <= ~clk_o;
            end else begin
                cuenta <= cuenta + 32'd1;
            end
        end
    end

endmodule