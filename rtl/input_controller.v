`timescale 1ns / 1ps

module input_controller (
    input  wire        clk,
    input  wire        reset,

    // Событие от PS2_Manager
    input  wire        key_ready,     // импульс: событие готово
    input  wire [3:0]  digit,         // введённая цифра
    input  wire [1:0]  flags,         // flags[0] = цифра, flags[1] = Enter

    // Ответ от вычислительного автомата
    input  wire        fsm_R_O,
    input  wire [15:0] fsm_dataOut,
    input  wire [1:0]  fsm_ERROR,

    // Управление вычислительным автоматом
    output reg         fsm_R_I,
    output reg  [7:0]  fsm_dataIn,

    // Данные для SevenSegmentLED
    output reg  [31:0] display_number
);

    localparam NUMBER_F = 0;
    localparam ENTER_F  = 1;

    reg [3:0] current_value;
    reg       busy;

    initial begin
        current_value  = 4'd0;
        busy           = 1'b0;
        fsm_R_I        = 1'b0;
        fsm_dataIn     = 8'd0;
        display_number = 32'd0;
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_value  <= 4'd0;
            busy           <= 1'b0;
            fsm_R_I        <= 1'b0;
            fsm_dataIn     <= 8'd0;
            display_number <= 32'd0;
        end
        else begin
            // По умолчанию R_I активен только 1 такт
            fsm_R_I <= 1'b0;

            // Если пришёл результат от factorial_fsm
            if (fsm_R_O) begin
                busy <= 1'b0;

                if (fsm_ERROR == 2'b00) begin
                    // Показать результат в младших 16 битах
                    display_number <= {16'd0, fsm_dataOut};
                end
                else begin
                    // Показать код ошибки в формате ...E1 / ...E2
                    display_number <= {24'd0, 4'hE, 2'b00, fsm_ERROR};
                end
            end

            // Обработка клавиатурного события
            if (key_ready && !busy) begin
                // Введена цифра
                if (flags[NUMBER_F]) begin
                    current_value  <= digit;
                    display_number <= {28'd0, digit};
                end

                // Нажат Enter
                if (flags[ENTER_F]) begin
                    fsm_dataIn <= {4'd0, current_value}; // число без знака
                    fsm_R_I    <= 1'b1;
                    busy       <= 1'b1;
                end
            end
        end
    end

endmodule