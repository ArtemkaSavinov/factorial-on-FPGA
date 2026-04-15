`timescale 1ns/1ps  // Единица времени 1 нс, точность 1 пс

module Testbench;

    // ================= ОБЪЯВЛЕНИЕ СИГНАЛОВ =================
    // Входы тестового блока (выходы модуля)
    wire [15:0] dataOut;
    wire R_O;
    wire [1:0] ERROR;
    
    // Выходы тестового блока (входы модуля)
    reg clk;
    reg reset;
    reg R_I;
    reg [7:0] dataIn;

    // ================= ПОДКЛЮЧЕНИЕ МОДУЛЯ =================
    factorial_fsm uut (
        .clk(clk),
        .reset(reset),
        .R_I(R_I),
        .dataIn(dataIn),
        .dataOut(dataOut),
        .R_O(R_O),
        .ERROR(ERROR)
    );

    // ================= ГЕНЕРАЦИЯ ТАКТОВОГО СИГНАЛА =================
    // Период 10 нс (частота 100 МГц)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // Инверсия каждые 5 нс
    end

    // ================= ТЕСТИРОВАНИЕ =================
    integer i;
    
    initial begin
        // Инициализация сигналов
        reset = 0;
        R_I = 0;
        dataIn = 0;
        
        // Сброс модуля
        #12 reset = 1;
        #10 reset = 0;
        #10
        
        // ========== ТЕСТ 1: 0! = 1 ==========
        $display("Тест 1: 0! (вход: 00000000)");
        dataIn = 8'b00000000;
        R_I = 1;
        #10 R_I = 0;
        wait(R_O == 1);
        if (ERROR == 0 && dataOut == 1)
            $display("PASS: результат = %d", dataOut);
        else
            $display("FAIL: результат = %d, ошибка = %d", dataOut, ERROR);
        #20
        
        // ========== ТЕСТ 2: 1! = 1 ==========
        $display("Тест 2: 1! (вход: 00000001)");
        dataIn = 8'b00000001;
        R_I = 1;
        #10 R_I = 0;
        wait(R_O == 1);
        if (ERROR == 0 && dataOut == 1)
            $display("PASS: результат = %d", dataOut);
        else
            $display("FAIL: результат = %d, ошибка = %d", dataOut, ERROR);
        #20
        
        // ========== ТЕСТ 4: 5! = 120 ==========
        $display("Тест 4: 5! (вход: 00000101)");
        dataIn = 8'b00000101;
        R_I = 1;
        #10 R_I = 0;
        wait(R_O == 1);
        if (ERROR == 0 && dataOut == 120)
            $display("PASS: результат = %d", dataOut);
        else
            $display("FAIL: результат = %d, ошибка = %d", dataOut, ERROR);
        #20
        
        
        // ========== ТЕСТ 6: Отрицательное число (ERROR = 1) ==========
        $display("Тест 6: Отрицательное число (вход: 10000011)");
        dataIn = 8'b10000011;
        R_I = 1;
        #10 R_I = 0;
        wait(R_O == 1);
        if (ERROR == 1)
            $display("PASS: ошибка = %d (ожидалась 1)", ERROR);
        else
            $display("FAIL: ошибка = %d (ожидалась 1)", ERROR);
        #20
        
        // ========== ТЕСТ 7: Переполнение (ERROR = 2) ==========
        $display("Тест 7: Переполнение (вход: 00001001)");
        dataIn = 8'b00001001;
        R_I = 1;
        #10 R_I = 0;
        wait(R_O == 1);
        if (ERROR == 2)
            $display("PASS: ошибка = %d (ожидалась 2)", ERROR);
        else
            $display("FAIL: ошибка = %d (ожидалась 2)", ERROR);
        #20
        
        $finish;
    end

    // ================= МОНИТОРИНГ СИГНАЛОВ =================
    initial begin
        $monitor("Time=%0t | state=%d | dataIn=%b | dataOut=%d | R_O=%b | ERROR=%d",
                 $time, uut.state, dataIn, dataOut, R_O, ERROR);
    end

endmodule
