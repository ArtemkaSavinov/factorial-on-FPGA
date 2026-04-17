`timescale 1ns / 1ps

module PS2(
    input reset, // �������� �����

    input clk,
    input PS2_clk,
    input PS2_dat,
    output [7:0] out,
    output reg R_O,
    output reg ERROR
);


parameter WAIT_START_BIT = 0,
          IDLE = 1,
          WRITE = 2,
          PARITY_BIT = 3,
          STOP_BIT = 4;
reg [2:0] state;

reg [3:0] cnt = 0;
reg [7:0] PS2_buf;
reg [1:0] PS2_clk_sync, PS2_dat_sync;
reg PS2_clk_reg; // ��� ����������� negedge PS2_clk

assign out = PS2_buf;

initial
begin
    cnt = 0;
    R_O = 0;
    ERROR = 0;
    state = WAIT_START_BIT;
    PS2_buf = 0;
    PS2_clk_sync = 2'b11;
    PS2_dat_sync = 2'b11;
    PS2_clk_reg  = 'b1;
end


wire neg_PS2_clk; // ���������: ����� �������� ������������, �������� ������ ������������ negedge
assign neg_PS2_clk = ~PS2_clk_sync[1] & PS2_clk_reg; // �������� ������

always@(posedge clk)
begin    
    if(reset)
        begin
            cnt  <= 0;
            R_O <= 0;
            ERROR <= 0;
            state <= WAIT_START_BIT;
            PS2_buf <= 0;
            PS2_clk_sync <= 2'b11;
            PS2_dat_sync <= 2'b11;
            PS2_clk_reg  <= 'b1;
        end
     else 
     begin
        // �������������
        PS2_clk_sync <= {PS2_clk_sync[0], PS2_clk};
        PS2_dat_sync <= {PS2_dat_sync[0], PS2_dat};
        PS2_clk_reg  <= PS2_clk_sync[1];
        if(neg_PS2_clk)
            begin
                cnt <= cnt + 1;
                if(cnt == 4'd10)
                cnt <= 0;
                
                case(state)
                    //�������� ���������� ����
                    WAIT_START_BIT:
                    begin
                        R_O <= 0;
                        ERROR <= 0;
                        state <= ~PS2_dat_sync[1] ? WRITE : IDLE; // ��������: ������ PS2_dat - PS2_dat_sync[1]
                    end
                    
                    //�������� ����� ������
                    IDLE: 
                        if(cnt == 4'd10) 
                        begin
                            ERROR <= 1;
                            R_O <= 1;
                            state <= WAIT_START_BIT;
                        end
                        
                    //��������� ���� ������
                    WRITE: 
                    begin
                        if(cnt == 4'd8) 
                            state <= PARITY_BIT;
                        //����� ������, ��� ��� �������� ���������� � �������� ����
                        PS2_buf <= {PS2_dat_sync[1], PS2_buf[7:1]};
                        ERROR <= 0;                     
                    end 
                    
                    //��������� ���� ��������
                    PARITY_BIT: begin
                        if ((~(^PS2_buf)) == PS2_dat_sync[1])
                            state <= STOP_BIT;
                        else
                            state <= IDLE;
                        ERROR <= 0;
                    end
                    
                    STOP_BIT: begin
                        if (!PS2_dat_sync[1]) // ��������: ������ PS2_dat - PS2_dat_sync[1]
                            ERROR <= 1;
                        else
                            ERROR <= 0;                 
                        R_O <= 1;
                        state <= WAIT_START_BIT;
                        end
                        
                    default: begin
                        state <= WAIT_START_BIT;
                        R_O   <= 0;
                        ERROR <= 0;
                        end
                endcase
            end
            else if (state == WAIT_START_BIT) begin //�������������� �������� �������, ����� R_O ��� ������� ������ ���� ���� ����� �����
                    R_O <= 0;                
                end
     end
            
     if(neg_PS2_clk)begin
        cnt <= cnt + 1;
        if(cnt == 4'd10)
            cnt <= 0;
    end
end

   

endmodule