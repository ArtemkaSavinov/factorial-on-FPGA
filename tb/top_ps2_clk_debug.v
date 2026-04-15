`timescale 1ns / 1ps

module top_ps2_clk_debug (
    input  CLK,
    input  PS2_CLK,
    input  PS2_DAT,

    output [7:0] AN,
    output [6:0] SEG
);

reg [2:0] ps2c_sync = 3'b111;
reg [2:0] ps2d_sync = 3'b111;

always @(posedge CLK) begin
    ps2c_sync <= {ps2c_sync[1:0], PS2_CLK};
    ps2d_sync <= {ps2d_sync[1:0], PS2_DAT};
end

reg ps2c_prev = 1'b1;
reg ps2d_prev = 1'b1;

wire ps2c_fall = (ps2c_prev == 1'b1) && (ps2c_sync[2] == 1'b0);
wire ps2d_fall = (ps2d_prev == 1'b1) && (ps2d_sync[2] == 1'b0);

always @(posedge CLK) begin
    ps2c_prev <= ps2c_sync[2];
    ps2d_prev <= ps2d_sync[2];
end

reg [15:0] clk_fall_cnt = 16'h0000;
reg [15:0] dat_fall_cnt = 16'h0000;

always @(posedge CLK) begin
    if (ps2c_fall)
        clk_fall_cnt <= clk_fall_cnt + 16'd1;

    if (ps2d_fall)
        dat_fall_cnt <= dat_fall_cnt + 16'd1;
end

wire [31:0] number_to_display;
assign number_to_display = {clk_fall_cnt, dat_fall_cnt};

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

endmodule