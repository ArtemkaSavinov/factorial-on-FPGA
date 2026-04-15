## Clock signal
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { CLK }]; #IO_L12P_T1_MRCC_35 Sch=clk100mhz
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { CLK }];

## PS/2
set_property -dict { PACKAGE_PIN F4 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { PS2_CLK }]
set_property -dict { PACKAGE_PIN B2 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { PS2_DAT }]

## Reset button
#set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } [get_ports { RESET_BTN }]

## 7 segment display
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN T10} [get_ports { SEG[0] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN R10} [get_ports { SEG[1] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN K16} [get_ports { SEG[2] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN K13} [get_ports { SEG[3] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN P15} [get_ports { SEG[4] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN T11} [get_ports { SEG[5] }]
set_property -dict {IOSTANDARD LVCMOS33 PACKAGE_PIN L18} [get_ports { SEG[6] }]

set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports { AN[0] }]; #IO_L23P_T3_FOE_B_15 Sch=an[0]
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports { AN[1] }]; #IO_L23N_T3_FWE_B_15 Sch=an[1]
set_property -dict { PACKAGE_PIN T9 IOSTANDARD LVCMOS33 } [get_ports { AN[2] }]; #IO_L24P_T3_A01_D17_14 Sch=an[2]
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } [get_ports { AN[3] }]; #IO_L19P_T3_A22_15 Sch=an[3]
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } [get_ports { AN[4] }]; #IO_L8N_T1_D12_14 Sch=an[4]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } [get_ports { AN[5] }]; #IO_L14P_T2_SRCC_14 Sch=an[5]
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } [get_ports { AN[6] }]; #IO_L23P_T3_35 Sch=an[6]
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports { AN[7] }]; #IO_L23N_T3_A02_D18_14 Sch=an[7]
