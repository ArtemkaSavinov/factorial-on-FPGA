`timescale 1ns / 1ps

module top_ps2_display (
    input  CLK,
    input  PS2_CLK,
    input  PS2_DAT,

    output [7:0] AN,
    output [6:0] SEG
);

wire        ps2_ready;
wire [3:0]  ps2_out;
wire [1:0]  ps2_flags;

// Регистр отображаемого числа: 8 hex-цифр
reg [31:0] number_reg = 32'h00000000;

localparam NUMBER_F = 0;
localparam ENTER_F  = 1;

// -----------------------------
// PS/2 менеджер
// -----------------------------
PS2_Manager ps2_manager (
    .clk    (CLK),
    .PS2_dat(PS2_DAT),
    .PS2_clk(PS2_CLK),
    .R_O    (ps2_ready),
    .out    (ps2_out),
    .flags  (ps2_flags)
);

// -----------------------------
// Модуль семисегментных индикаторов
// -----------------------------
SevenSegmentLED #(
    .CLK_FREQ_HZ  (100_000_000),
    .DIGIT_RATE_HZ(1000)
) display (
    .clk    (CLK),
    .RESET  (1'b0),
    .NUMBER (number_reg),
    .AN_MASK(8'b00000000),
    .AN     (AN),
    .SEG    (SEG)
);

// -----------------------------
// Логика ввода числа
// -----------------------------
always @(posedge CLK) begin
    if (ps2_ready) begin
        if (ps2_flags[NUMBER_F]) begin
            number_reg <= {number_reg[27:0], ps2_out};
        end
        else if (ps2_flags[ENTER_F]) begin
            number_reg <= number_reg;
        end
    end
end

endmodule