`timescale 1ns / 1ps

module tb_FILTER;

    localparam size = 4;

    reg CLK;
    reg CLOCK_ENABLE;
    reg IN_SIGNAL;

    wire OUT_SIGNAL;
    wire OUT_SIGNAL_ENABLE;

    // DUT
    FILTER #(size) dut (
        .CLK(CLK),
        .CLOCK_ENABLE(CLOCK_ENABLE),
        .IN_SIGNAL(IN_SIGNAL),
        .OUT_SIGNAL(OUT_SIGNAL),
        .OUT_SIGNAL_ENABLE(OUT_SIGNAL_ENABLE)
    );

    // Генерация тактового сигнала
    initial begin
        CLK = 1'b0;
        forever #5 CLK = ~CLK;   // период 10 нс
    end

    // Генерация CLOCK_ENABLE
    initial begin
        CLOCK_ENABLE = 1'b1;
    end

    // Мониторинг
    initial begin
        $display(" time   CLK CE IN  OUT O_EN counter sync");
        $monitor("%5t   %b   %b  %b   %b    %b    %0d      %b",
                 $time, CLK, CLOCK_ENABLE, IN_SIGNAL,
                 OUT_SIGNAL, OUT_SIGNAL_ENABLE,
                 dut.counter, dut.IN_SIGNAL_SYNC);
    end

    // Основной тест
    initial begin
        IN_SIGNAL = 1'b0;

        // Небольшая пауза после старта
        #20;

        // =====================================================
        // 1. Стабильный 0
        // =====================================================
        #40;

        // =====================================================
        // 2. Имитация дребезга при переходе 0 -> 1
        // =====================================================
        $display("\n--- Bounce 0 -> 1 ---");
        $srandom(33985);
        repeat($urandom_range(150,0))
        begin
            IN_SIGNAL = $random;
            #3;
        end

        // Затем удерживаем стабильную 1
        IN_SIGNAL = 1'b1;
        #200;

        // =====================================================
        // 3. Имитация дребезга при переходе 1 -> 0
        // =====================================================
        $display("\n--- Bounce 1 -> 0 ---");
        $srandom(33985);
        repeat($urandom_range(150,0))
        begin
            IN_SIGNAL = $random;
            #3;
        end

        // Затем удерживаем стабильный 0
        IN_SIGNAL = 1'b0;
        #200;

        // =====================================================
        // 4. Ещё один случайный участок дребезга
        // =====================================================
        $display("\n--- Random bounce fragment ---");
        $srandom(33985);
        repeat($urandom_range(150,0))
        begin
            IN_SIGNAL = $random;
            #3;
        end

        // Стабилизируем вход
        IN_SIGNAL = 1'b1;
        #100;
        IN_SIGNAL = 1'b0;
        #100;

        $display("\nSimulation finished.");
        $stop;
    end

endmodule