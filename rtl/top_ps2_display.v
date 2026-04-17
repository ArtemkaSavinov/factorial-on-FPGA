`timescale 1ns / 1ps

module top_ps2_display(
    input CLK,
    input RESET,
    input PS2_clk,
    input PS2_dat,
    output [7:0] AN,
    output [6:0] SEG
);

localparam NUMBER_F = 0;
localparam ENTER_F  = 1;

wire        key_ready;
wire [3:0]  key_value;
wire [1:0]  key_flags;

reg [31:0] number_reg;
reg [3:0]  digits_count;   // сколько символов сейчас отображаем: 0..8

wire [7:0] an_mask;


// фильтр дребезга контактов
reg [19:0] ce_counter;
wire ce_slow;

always @(posedge CLK) begin
    ce_counter <= ce_counter + 1;
end

assign ce_slow = (ce_counter == 20'd0);

// -------------------------
// Debounce reset
// -------------------------
wire reset_clean;
wire reset_pulse;

FILTER #(.size(4)) reset_filter (
    .CLK(CLK),
    .CLOCK_ENABLE(ce_slow),
    .IN_SIGNAL(RESET),
    .OUT_SIGNAL(reset_clean),
    .OUT_SIGNAL_ENABLE(reset_pulse)
);

// �?спользуем импульсный reset
wire RESET_SYNC = reset_pulse;

// -------------------------
// PS/2 manager
// -------------------------
PS2_Manager ps2_manager (
    .clk(CLK),
    .reset(RESET_SYNC),
    .PS2_dat(PS2_dat),
    .PS2_clk(PS2_clk),
    .R_O(key_ready),
    .out(key_value),
    .flags(key_flags)
);

// -------------------------
// Накопление вводимого числа
// -------------------------
always @(posedge CLK) begin
    if (RESET_SYNC) begin
        number_reg   <= 32'd0;
        digits_count <= 4'd0;
    end
    else begin
        if (key_ready) begin
            if (key_flags[NUMBER_F]) begin
                number_reg <= {number_reg[27:0], key_value};

                if (digits_count < 4'd8)
                    digits_count <= digits_count + 4'd1;
                else
                    digits_count <= 4'd8;
            end
            else if (key_flags[ENTER_F]) begin
                // при желании Enter можно использовать, например, для очистки:
                // number_reg   <= 32'd0;
                // digits_count <= 4'd0;
            end
        end
    end
end

// -------------------------
// Маска индикаторов
// Показываем только введённые разряды
// -------------------------
assign an_mask =
    (digits_count == 4'd0) ? 8'b11111111 :
    (digits_count == 4'd1) ? 8'b11111110 :
    (digits_count == 4'd2) ? 8'b11111100 :
    (digits_count == 4'd3) ? 8'b11111000 :
    (digits_count == 4'd4) ? 8'b11110000 :
    (digits_count == 4'd5) ? 8'b11100000 :
    (digits_count == 4'd6) ? 8'b11000000 :
    (digits_count == 4'd7) ? 8'b10000000 :
                             8'b00000000;

// -------------------------
// Драйвер семисегментников
// -------------------------
SevenSegmentLED #(
    .CLK_FREQ_HZ(100_000_000),
    .DIGIT_RATE_HZ(1000)
) display (
    .clk(CLK),
    .RESET(RESET_SYNC),
    .NUMBER(number_reg),
    .AN_MASK(an_mask),
    .AN(AN),
    .SEG(SEG)
);

endmodule