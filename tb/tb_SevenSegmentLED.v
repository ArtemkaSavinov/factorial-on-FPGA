`timescale 1ns / 1ps

module tb_SevenSegmentLED;

    reg         clk;
    reg         RESET;
    reg  [31:0] NUMBER;
    reg  [7:0]  AN_MASK;

    wire [7:0]  AN;
    wire [6:0]  SEG;

    SevenSegmentLED dut (
        .clk    (clk),
        .RESET  (RESET),
        .NUMBER (NUMBER),
        .AN_MASK(AN_MASK),
        .AN     (AN),
        .SEG    (SEG)
    );

    // Тактовый сигнал
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Какой индикатор сейчас активен
    reg [2:0] active_digit;

    // Какой hex-символ реально выводится
    reg [3:0] shown_hex;

    // Для удобства: флаг "что-то отображается"
    reg display_valid;

    // Декодирование активного индикатора по AN
    always @* begin
        display_valid = 1'b1;
        case (AN)
            8'b11111110: active_digit = 3'd0;
            8'b11111101: active_digit = 3'd1;
            8'b11111011: active_digit = 3'd2;
            8'b11110111: active_digit = 3'd3;
            8'b11101111: active_digit = 3'd4;
            8'b11011111: active_digit = 3'd5;
            8'b10111111: active_digit = 3'd6;
            8'b01111111: active_digit = 3'd7;
            default: begin
                active_digit  = 3'd0;
                display_valid = 1'b0;
            end
        endcase
    end

    // Обратное декодирование SEG -> hex
    always @* begin
        case (SEG)
            7'b1000000: shown_hex = 4'h0;
            7'b1111001: shown_hex = 4'h1;
            7'b0100100: shown_hex = 4'h2;
            7'b0110000: shown_hex = 4'h3;
            7'b0011001: shown_hex = 4'h4;
            7'b0010010: shown_hex = 4'h5;
            7'b0000010: shown_hex = 4'h6;
            7'b1111000: shown_hex = 4'h7;
            7'b0000000: shown_hex = 4'h8;
            7'b0010000: shown_hex = 4'h9;
            7'b0001000: shown_hex = 4'hA;
            7'b0000011: shown_hex = 4'hB;
            7'b1000110: shown_hex = 4'hC;
            7'b0100001: shown_hex = 4'hD;
            7'b0000110: shown_hex = 4'hE;
            7'b0001110: shown_hex = 4'hF;
            default:    shown_hex = 4'hF; // можно заменить отдельным invalid-флагом
        endcase
    end

    // "Регистр наблюдения" - снимок текущего состояния дисплея
    reg [31:0] observed_number;

    always @(posedge clk) begin
        if (RESET) begin
            observed_number <= 32'h00000000;
        end else if (display_valid) begin
            observed_number[active_digit*4 +: 4] <= shown_hex;
        end
    end

    initial begin
        RESET   = 1'b1;
        NUMBER  = 32'h00000000;
        AN_MASK = 8'b00000000;

        #30;
        @(posedge clk);
        RESET <= 1'b0;

        NUMBER <= 32'h1234ABCD;
        #200;

        NUMBER <= 32'hDEADBEEF;
        #200;

        @(posedge clk);
        RESET <= 1'b1;
        #20;
        @(posedge clk);
        RESET <= 1'b0;

        NUMBER <= 32'hCAFEBABE;
        #200;

        $stop;
    end

    initial begin
        $monitor("t=%0t RESET=%b NUMBER=%h AN=%b SEG=%b active_digit=%0d shown_hex=%h observed=%h",
                 $time, RESET, NUMBER, AN, SEG, active_digit, shown_hex, observed_number);
    end

endmodule