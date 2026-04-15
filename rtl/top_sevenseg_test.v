`timescale 1ns / 1ps

module top_sevenseg_test (
    input  wire       CLK,
    output wire [7:0] AN,
    output wire [6:0] SEG
);

    // Число для отображения (каждые 4 бита = одна цифра)
    // Здесь будет отображаться: 1234ABCD (hex)
    wire [31:0] number;
    assign number = 32'h000b00b5;
    
    

    SevenSegmentLED display (
        .clk     (CLK),
        .RESET   (1'b0),          // не в reset
        .NUMBER  (number),
        .AN_MASK (8'b00000000),  // включены все разряды
        .AN      (AN),
        .SEG     (SEG)
    );

endmodule