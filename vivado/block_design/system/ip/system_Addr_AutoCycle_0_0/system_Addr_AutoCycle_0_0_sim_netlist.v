// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Tue Dec  1 23:14:27 2026
// Host        : ChristofferBJ running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_Addr_AutoCycle_0_0/system_Addr_AutoCycle_0_0_sim_netlist.v
// Design      : system_Addr_AutoCycle_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "system_Addr_AutoCycle_0_0,Addr_AutoCycle,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "Addr_AutoCycle,Vivado 2026.1" *) 
(* NotValidForBitStream *)
module system_Addr_AutoCycle_0_0
   (clk,
    rst,
    en,
    advance,
    addr);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 clk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME clk, ASSOCIATED_RESET rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *) input clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 rst RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME rst, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input rst;
  input en;
  input advance;
  output [3:0]addr;

  wire [3:0]addr;
  wire advance;
  wire clk;
  wire en;
  wire rst;

  system_Addr_AutoCycle_0_0_Addr_AutoCycle inst
       (.addr(addr),
        .advance(advance),
        .clk(clk),
        .en(en),
        .rst(rst));
endmodule

(* ORIG_REF_NAME = "Addr_AutoCycle" *) 
module system_Addr_AutoCycle_0_0_Addr_AutoCycle
   (addr,
    advance,
    en,
    clk,
    rst);
  output [3:0]addr;
  input advance;
  input en;
  input clk;
  input rst;

  wire [3:0]addr;
  wire advance;
  wire clk;
  wire en;
  wire \position[0]_i_1_n_0 ;
  wire \position[1]_i_1_n_0 ;
  wire \position[2]_i_1_n_0 ;
  wire \position[3]_i_1_n_0 ;
  wire \position[3]_i_2_n_0 ;
  wire rst;

  LUT2 #(
    .INIT(4'h7)) 
    \position[0]_i_1 
       (.I0(addr[0]),
        .I1(en),
        .O(\position[0]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'h28)) 
    \position[1]_i_1 
       (.I0(en),
        .I1(addr[0]),
        .I2(addr[1]),
        .O(\position[1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'h0AA0A020)) 
    \position[2]_i_1 
       (.I0(en),
        .I1(addr[3]),
        .I2(addr[2]),
        .I3(addr[0]),
        .I4(addr[1]),
        .O(\position[2]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'hB)) 
    \position[3]_i_1 
       (.I0(advance),
        .I1(en),
        .O(\position[3]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'h28888808)) 
    \position[3]_i_2 
       (.I0(en),
        .I1(addr[3]),
        .I2(addr[2]),
        .I3(addr[0]),
        .I4(addr[1]),
        .O(\position[3]_i_2_n_0 ));
  FDPE #(
    .INIT(1'b1)) 
    \position_reg[0] 
       (.C(clk),
        .CE(\position[3]_i_1_n_0 ),
        .D(\position[0]_i_1_n_0 ),
        .PRE(rst),
        .Q(addr[0]));
  FDCE #(
    .INIT(1'b0)) 
    \position_reg[1] 
       (.C(clk),
        .CE(\position[3]_i_1_n_0 ),
        .CLR(rst),
        .D(\position[1]_i_1_n_0 ),
        .Q(addr[1]));
  FDCE #(
    .INIT(1'b0)) 
    \position_reg[2] 
       (.C(clk),
        .CE(\position[3]_i_1_n_0 ),
        .CLR(rst),
        .D(\position[2]_i_1_n_0 ),
        .Q(addr[2]));
  FDCE #(
    .INIT(1'b0)) 
    \position_reg[3] 
       (.C(clk),
        .CE(\position[3]_i_1_n_0 ),
        .CLR(rst),
        .D(\position[3]_i_2_n_0 ),
        .Q(addr[3]));
endmodule
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
