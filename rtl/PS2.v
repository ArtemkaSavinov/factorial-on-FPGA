`timescale 1ns / 1ps

module PS2 (
    input  wire       clk,
    input  wire       PS2_clk,
    input  wire       PS2_dat,
    output reg  [7:0] out,
    output reg        R_O,
    output reg        ERROR
);

    // ------------------------------------------------------------
    // 1) Синхронизация асинхронных входов в домен clk
    // ------------------------------------------------------------
    reg [2:0] ps2c_sync = 3'b111;
    reg [2:0] ps2d_sync = 3'b111;

    always @(posedge clk) begin
        ps2c_sync <= {ps2c_sync[1:0], PS2_clk};
        ps2d_sync <= {ps2d_sync[1:0], PS2_dat};
    end

    // ------------------------------------------------------------
    // 2) Простейший цифровой фильтр для PS2_clk
    //    Меняем состояние только если несколько тактов подряд
    //    видим одинаковый уровень
    // ------------------------------------------------------------
    reg [7:0] clk_filter = 8'hFF;
    reg       ps2c_filt  = 1'b1;
    reg       ps2c_prev  = 1'b1;

    always @(posedge clk) begin
        clk_filter <= {clk_filter[6:0], ps2c_sync[2]};

        if (clk_filter == 8'hFF)
            ps2c_filt <= 1'b1;
        else if (clk_filter == 8'h00)
            ps2c_filt <= 1'b0;

        ps2c_prev <= ps2c_filt;
    end

    // Спад отфильтрованного PS2_clk
    wire ps2c_fall;
    assign ps2c_fall = (ps2c_prev == 1'b1) && (ps2c_filt == 1'b0);

    // Отфильтрованный/синхронизированный data
    wire ps2d_sample;
    assign ps2d_sample = ps2d_sync[2];

    // ------------------------------------------------------------
    // 3) Приём 11-битного кадра PS/2
    //    bit 0  = start (0)
    //    bit 1-8= data[0]..data[7] (LSB first)
    //    bit 9  = parity (odd)
    //    bit 10 = stop (1)
    // ------------------------------------------------------------
    reg [3:0] bit_count = 4'd0;
    reg [10:0] frame    = 11'd0;
    reg receiving       = 1'b0;

    always @(posedge clk) begin
        // Импульс готовности - на 1 такт clk
        R_O <= 1'b0;

        if (ps2c_fall) begin
            if (!receiving) begin
                // Ждём стартовый бит
                if (ps2d_sample == 1'b0) begin
                    receiving <= 1'b1;
                    bit_count <= 4'd0;
                    frame     <= 11'd0;
                end
            end
            else begin
                // Сохраняем очередной бит кадра
                frame[bit_count] <= ps2d_sample;

                if (bit_count == 4'd9) begin
                    // Только что приняли:
                    // frame[0..7]  = data bits
                    // frame[8]     = parity
                    // текущий ps2d_sample = stop bit

                    receiving <= 1'b0;
                    bit_count <= 4'd0;

                    // Проверка стоп-бита
                    if (ps2d_sample != 1'b1) begin
                        ERROR <= 1'b1;
                        R_O   <= 1'b1;
                    end
                    else begin
                        // Проверка odd parity:
                        // ^frame[7:0] = XOR всех 8 бит данных
                        // Для odd parity: data_xor ^ parity_bit должно быть 1
                        if ((^frame[7:0]) ^ frame[8]) begin
                            out   <= frame[7:0];
                            ERROR <= 1'b0;
                            R_O   <= 1'b1;
                        end
                        else begin
                            ERROR <= 1'b1;
                            R_O   <= 1'b1;
                        end
                    end
                end
                else begin
                    bit_count <= bit_count + 4'd1;
                end
            end
        end
    end

endmodule