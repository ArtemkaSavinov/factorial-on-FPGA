`timescale 1ns / 1ps

module top_ps2_debug (
    input  CLK,
    input  PS2_CLK,
    input  PS2_DAT,

    output [7:0] AN,
    output [6:0] SEG
);

wire [7:0] ps2_out;
wire       ps2_ready;
wire       ps2_error;

// Что будем показывать
reg [7:0] last_byte   = 8'h00;
reg [7:0] packet_cnt  = 8'h00;
reg [7:0] error_cnt   = 8'h00;

// Формируем число для 8 индикаторов:
// [31:24] = error_cnt
// [23:16] = packet_cnt
// [15:8]  = 00
// [7:0]   = last_byte
wire [31:0] number_to_display;
assign number_to_display = {error_cnt, packet_cnt, 8'h00, last_byte};

// -----------------------------
// Надёжный PS/2-приёмник
// -----------------------------
PS2 ps2_inst (
    .clk    (CLK),
    .PS2_clk(PS2_CLK),
    .PS2_dat(PS2_DAT),
    .out    (ps2_out),
    .R_O    (ps2_ready),
    .ERROR  (ps2_error)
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
    .NUMBER (number_to_display),
    .AN_MASK(8'b00000000),
    .AN     (AN),
    .SEG    (SEG)
);

// -----------------------------
// Фиксация принятых пакетов
// -----------------------------
always @(posedge CLK) begin
    if (ps2_ready) begin
        last_byte  <= ps2_out;
        packet_cnt <= packet_cnt + 8'd1;

        if (ps2_error)
            error_cnt <= error_cnt + 8'd1;
    end
end

endmodule