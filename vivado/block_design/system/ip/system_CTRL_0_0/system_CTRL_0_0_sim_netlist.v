// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Thu Nov 26 11:31:07 2026
// Host        : ChristofferBJ running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_CTRL_0_0/system_CTRL_0_0_sim_netlist.v
// Design      : system_CTRL_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "system_CTRL_0_0,CTRL,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "CTRL,Vivado 2026.1" *) 
(* NotValidForBitStream *)
module system_CTRL_0_0
   (clk,
    rst,
    en,
    addr1,
    data1,
    data_ready,
    cs,
    SCLK,
    MOSI,
    MISO);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 clk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME clk, ASSOCIATED_RESET rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *) input clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 rst RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME rst, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input rst;
  input en;
  input [7:0]addr1;
  output [7:0]data1;
  output data_ready;
  output cs;
  output SCLK;
  output MOSI;
  input MISO;

  wire MISO;
  wire MOSI;
  wire SCLK;
  wire [7:0]addr1;
  wire clk;
  wire cs;
  wire [7:0]data1;
  wire data_ready;
  wire en;
  wire rst;

  system_CTRL_0_0_CTRL inst
       (.MISO(MISO),
        .MOSI(MOSI),
        .SCLK(SCLK),
        .addr1(addr1[6:0]),
        .clk(clk),
        .cs(cs),
        .data1(data1),
        .data_ready(data_ready),
        .en(en),
        .rst(rst));
endmodule

(* ORIG_REF_NAME = "CTRL" *) 
module system_CTRL_0_0_CTRL
   (data1,
    data_ready,
    cs,
    SCLK,
    MOSI,
    clk,
    rst,
    en,
    addr1,
    MISO);
  output [7:0]data1;
  output data_ready;
  output cs;
  output SCLK;
  output MOSI;
  input clk;
  input rst;
  input en;
  input [6:0]addr1;
  input MISO;

  wire \FSM_onehot_current_state[0]_i_1_n_0 ;
  wire \FSM_onehot_current_state[0]_i_2_n_0 ;
  wire \FSM_onehot_current_state[1]_i_1_n_0 ;
  wire \FSM_onehot_current_state[2]_i_1_n_0 ;
  wire \FSM_onehot_current_state[3]_i_1_n_0 ;
  wire \FSM_onehot_current_state[4]_i_1_n_0 ;
  wire \FSM_onehot_current_state[5]_i_1_n_0 ;
  wire \FSM_onehot_current_state[6]_i_1_n_0 ;
  wire \FSM_onehot_current_state[7]_i_1_n_0 ;
  wire \FSM_onehot_current_state[8]_i_1_n_0 ;
  wire \FSM_onehot_current_state_reg_n_0_[0] ;
  wire \FSM_onehot_current_state_reg_n_0_[1] ;
  wire \FSM_onehot_current_state_reg_n_0_[2] ;
  wire \FSM_onehot_current_state_reg_n_0_[3] ;
  wire \FSM_onehot_current_state_reg_n_0_[4] ;
  wire \FSM_onehot_current_state_reg_n_0_[5] ;
  wire \FSM_onehot_current_state_reg_n_0_[6] ;
  wire \FSM_onehot_current_state_reg_n_0_[7] ;
  wire \FSM_onehot_current_state_reg_n_0_[8] ;
  wire \FSM_onehot_current_state_reg_n_0_[9] ;
  wire MISO;
  wire MOSI;
  wire MOSI_reg_i_1_n_0;
  wire MOSI_reg_i_2_n_0;
  wire SCLK;
  wire SCLK_reg_i_1_n_0;
  wire SCLK_reg_i_2_n_0;
  wire SCLK_reg_i_3_n_0;
  wire SCLK_reg_i_4_n_0;
  wire [6:0]addr1;
  wire [0:0]addr_reg;
  wire \addr_reg[0]_i_1_n_0 ;
  wire \addr_reg[1]_i_1_n_0 ;
  wire \addr_reg[2]_i_1_n_0 ;
  wire \addr_reg[3]_i_1_n_0 ;
  wire \addr_reg[4]_i_1_n_0 ;
  wire \addr_reg[5]_i_1_n_0 ;
  wire \addr_reg[6]_i_1_n_0 ;
  wire \addr_reg[7]_i_2_n_0 ;
  wire [0:0]addr_reg_conf;
  wire [15:7]addr_reg_conf0_in;
  wire cfg_step_i_1_n_0;
  wire clk;
  wire conf_flag;
  wire conf_flag_i_1_n_0;
  wire \count[0]_i_1_n_0 ;
  wire \count[1]_i_1_n_0 ;
  wire \count[2]_i_1_n_0 ;
  wire [0:0]count_conf;
  wire \count_conf[0]_i_1_n_0 ;
  wire \count_conf[1]_i_1_n_0 ;
  wire \count_conf[2]_i_1_n_0 ;
  wire \count_conf[3]_i_2_n_0 ;
  wire \count_conf_reg_n_0_[0] ;
  wire \count_conf_reg_n_0_[1] ;
  wire \count_conf_reg_n_0_[2] ;
  wire \count_conf_reg_n_0_[3] ;
  wire \count_reg_n_0_[0] ;
  wire \count_reg_n_0_[1] ;
  wire \count_reg_n_0_[2] ;
  wire cs;
  wire cs_reg_i_1_n_0;
  wire cs_reg_i_2_n_0;
  wire [7:0]data1;
  wire \data1_reg[0]_i_1_n_0 ;
  wire \data1_reg[1]_i_1_n_0 ;
  wire \data1_reg[2]_i_1_n_0 ;
  wire \data1_reg[3]_i_1_n_0 ;
  wire \data1_reg[4]_i_1_n_0 ;
  wire \data1_reg[5]_i_1_n_0 ;
  wire \data1_reg[6]_i_1_n_0 ;
  wire \data1_reg[7]_i_1_n_0 ;
  wire \data1_reg[7]_i_2_n_0 ;
  wire data_ready;
  wire [0:0]data_reg;
  wire \data_reg[0]_i_1_n_0 ;
  wire \data_reg[1]_i_1_n_0 ;
  wire \data_reg[2]_i_1_n_0 ;
  wire \data_reg[3]_i_1_n_0 ;
  wire \data_reg[4]_i_1_n_0 ;
  wire \data_reg[5]_i_1_n_0 ;
  wire \data_reg[6]_i_1_n_0 ;
  wire \data_reg[7]_i_2_n_0 ;
  wire \data_reg_reg_n_0_[7] ;
  wire en;
  wire [7:1]in12;
  wire [8:8]in13;
  wire [15:7]in14;
  wire [7:1]in16;
  wire p_0_in;
  wire p_1_in;
  wire rst;

  LUT6 #(
    .INIT(64'hAAEAFFFFAAEAAAEA)) 
    \FSM_onehot_current_state[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(conf_flag),
        .I3(en),
        .I4(\FSM_onehot_current_state[0]_i_2_n_0 ),
        .I5(\FSM_onehot_current_state_reg_n_0_[3] ),
        .O(\FSM_onehot_current_state[0]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hFF7F)) 
    \FSM_onehot_current_state[0]_i_2 
       (.I0(\count_conf_reg_n_0_[3] ),
        .I1(\count_conf_reg_n_0_[1] ),
        .I2(\count_conf_reg_n_0_[2] ),
        .I3(\count_conf_reg_n_0_[0] ),
        .O(\FSM_onehot_current_state[0]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT2 #(
    .INIT(4'h2)) 
    \FSM_onehot_current_state[1]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(conf_flag),
        .O(\FSM_onehot_current_state[1]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFF2AAAAAAA)) 
    \FSM_onehot_current_state[2]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\count_conf_reg_n_0_[3] ),
        .I2(\count_conf_reg_n_0_[1] ),
        .I3(\count_conf_reg_n_0_[2] ),
        .I4(\count_conf_reg_n_0_[0] ),
        .I5(\FSM_onehot_current_state_reg_n_0_[1] ),
        .O(\FSM_onehot_current_state[2]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'hECCCCCCC0CCCCCCC)) 
    \FSM_onehot_current_state[3]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I2(\count_conf_reg_n_0_[3] ),
        .I3(\count_conf_reg_n_0_[1] ),
        .I4(\count_conf_reg_n_0_[2] ),
        .I5(\count_conf_reg_n_0_[0] ),
        .O(\FSM_onehot_current_state[3]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'h80)) 
    \FSM_onehot_current_state[4]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(conf_flag),
        .I2(en),
        .O(\FSM_onehot_current_state[4]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFFF2AAA)) 
    \FSM_onehot_current_state[5]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I1(\count_reg_n_0_[1] ),
        .I2(\count_reg_n_0_[0] ),
        .I3(\count_reg_n_0_[2] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[4] ),
        .O(\FSM_onehot_current_state[5]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hEAAA2AAA)) 
    \FSM_onehot_current_state[6]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[6] ),
        .I1(\count_reg_n_0_[1] ),
        .I2(\count_reg_n_0_[0] ),
        .I3(\count_reg_n_0_[2] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[5] ),
        .O(\FSM_onehot_current_state[6]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT5 #(
    .INIT(32'hEAAA2AAA)) 
    \FSM_onehot_current_state[7]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(\count_reg_n_0_[1] ),
        .I2(\count_reg_n_0_[0] ),
        .I3(\count_reg_n_0_[2] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[6] ),
        .O(\FSM_onehot_current_state[7]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT4 #(
    .INIT(16'h8000)) 
    \FSM_onehot_current_state[8]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(\count_reg_n_0_[2] ),
        .I2(\count_reg_n_0_[0] ),
        .I3(\count_reg_n_0_[1] ),
        .O(\FSM_onehot_current_state[8]_i_1_n_0 ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDPE #(
    .INIT(1'b1)) 
    \FSM_onehot_current_state_reg[0] 
       (.C(clk),
        .CE(1'b1),
        .D(\FSM_onehot_current_state[0]_i_1_n_0 ),
        .PRE(rst),
        .Q(\FSM_onehot_current_state_reg_n_0_[0] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[1] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[1]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[1] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[2] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[2]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[2] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[3] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[3]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[3] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[4] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[4]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[4] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[5] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[5]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[5] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[6] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[6]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[6] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[7] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[7]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[7] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[8] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state[8]_i_1_n_0 ),
        .Q(\FSM_onehot_current_state_reg_n_0_[8] ));
  (* FSM_ENCODED_STATES = "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000" *) 
  FDCE #(
    .INIT(1'b0)) 
    \FSM_onehot_current_state_reg[9] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\FSM_onehot_current_state_reg_n_0_[8] ),
        .Q(\FSM_onehot_current_state_reg_n_0_[9] ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    MOSI_reg
       (.CLR(1'b0),
        .D(MOSI_reg_i_1_n_0),
        .G(MOSI_reg_i_2_n_0),
        .GE(1'b1),
        .Q(MOSI));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT4 #(
    .INIT(16'hF888)) 
    MOSI_reg_i_1
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(p_0_in),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(p_1_in),
        .O(MOSI_reg_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT3 #(
    .INIT(8'hFE)) 
    MOSI_reg_i_2
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .O(MOSI_reg_i_2_n_0));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    SCLK_reg
       (.CLR(1'b0),
        .D(SCLK_reg_i_1_n_0),
        .G(SCLK_reg_i_2_n_0),
        .GE(1'b1),
        .Q(SCLK));
  LUT6 #(
    .INIT(64'hFFFCFFFCFFFFFFFE)) 
    SCLK_reg_i_1
       (.I0(SCLK_reg_i_3_n_0),
        .I1(\FSM_onehot_current_state_reg_n_0_[6] ),
        .I2(SCLK_reg_i_4_n_0),
        .I3(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I5(clk),
        .O(SCLK_reg_i_1_n_0));
  LUT6 #(
    .INIT(64'hFFFFFFFFFFFFFFFE)) 
    SCLK_reg_i_2
       (.I0(cs_reg_i_2_n_0),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I5(\FSM_onehot_current_state_reg_n_0_[3] ),
        .O(SCLK_reg_i_2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair11" *) 
  LUT2 #(
    .INIT(4'hE)) 
    SCLK_reg_i_3
       (.I0(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[7] ),
        .O(SCLK_reg_i_3_n_0));
  (* SOFT_HLUTNM = "soft_lutpair9" *) 
  LUT2 #(
    .INIT(4'hE)) 
    SCLK_reg_i_4
       (.I0(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[9] ),
        .O(SCLK_reg_i_4_n_0));
  (* SOFT_HLUTNM = "soft_lutpair10" *) 
  LUT3 #(
    .INIT(8'hF8)) 
    \addr_reg[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I1(addr1[0]),
        .I2(\FSM_onehot_current_state_reg_n_0_[0] ),
        .O(\addr_reg[0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[1]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[1]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[1]),
        .O(\addr_reg[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[2]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[2]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[2]),
        .O(\addr_reg[2]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[3]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[3]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[3]),
        .O(\addr_reg[3]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[4]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[4]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[4]),
        .O(\addr_reg[4]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[5]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[5]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[5]),
        .O(\addr_reg[5]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hFFEAEAEA)) 
    \addr_reg[6]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(in16[6]),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I4(addr1[6]),
        .O(\addr_reg[6]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'hFE)) 
    \addr_reg[7]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[0] ),
        .O(addr_reg));
  (* SOFT_HLUTNM = "soft_lutpair10" *) 
  LUT3 #(
    .INIT(8'hFE)) 
    \addr_reg[7]_i_2 
       (.I0(\FSM_onehot_current_state_reg_n_0_[4] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(in16[7]),
        .O(\addr_reg[7]_i_2_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair14" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[10]_i_1 
       (.I0(in14[10]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[10]));
  (* SOFT_HLUTNM = "soft_lutpair13" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[11]_i_1 
       (.I0(in14[11]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[11]));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT3 #(
    .INIT(8'hF8)) 
    \addr_reg_conf[12]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(in14[12]),
        .I2(\FSM_onehot_current_state_reg_n_0_[1] ),
        .O(addr_reg_conf0_in[12]));
  (* SOFT_HLUTNM = "soft_lutpair13" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[13]_i_1 
       (.I0(in14[13]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[13]));
  (* SOFT_HLUTNM = "soft_lutpair12" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[14]_i_1 
       (.I0(in14[14]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[14]));
  LUT3 #(
    .INIT(8'hFE)) 
    \addr_reg_conf[15]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[1] ),
        .O(addr_reg_conf));
  (* SOFT_HLUTNM = "soft_lutpair12" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[15]_i_2 
       (.I0(in14[15]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[15]));
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[7]_i_1 
       (.I0(in14[7]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[7]));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT4 #(
    .INIT(16'hF888)) 
    \addr_reg_conf[8]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[1] ),
        .I1(in13),
        .I2(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I3(in14[8]),
        .O(addr_reg_conf0_in[8]));
  (* SOFT_HLUTNM = "soft_lutpair14" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \addr_reg_conf[9]_i_1 
       (.I0(in14[9]),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .O(addr_reg_conf0_in[9]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[10] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[10]),
        .Q(in14[11]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[11] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[11]),
        .Q(in14[12]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[12] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[12]),
        .Q(in14[13]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[13] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[13]),
        .Q(in14[14]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[14] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[14]),
        .Q(in14[15]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[15] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[15]),
        .Q(p_0_in));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[6] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(\FSM_onehot_current_state_reg_n_0_[1] ),
        .Q(in14[7]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[7] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[7]),
        .Q(in14[8]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[8] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[8]),
        .Q(in14[9]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_conf_reg[9] 
       (.C(clk),
        .CE(addr_reg_conf),
        .CLR(rst),
        .D(addr_reg_conf0_in[9]),
        .Q(in14[10]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[0] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[0]_i_1_n_0 ),
        .Q(in16[1]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[1] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[1]_i_1_n_0 ),
        .Q(in16[2]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[2] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[2]_i_1_n_0 ),
        .Q(in16[3]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[3] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[3]_i_1_n_0 ),
        .Q(in16[4]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[4] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[4]_i_1_n_0 ),
        .Q(in16[5]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[5] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[5]_i_1_n_0 ),
        .Q(in16[6]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[6] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[6]_i_1_n_0 ),
        .Q(in16[7]));
  FDCE #(
    .INIT(1'b0)) 
    \addr_reg_reg[7] 
       (.C(clk),
        .CE(addr_reg),
        .CLR(rst),
        .D(\addr_reg[7]_i_2_n_0 ),
        .Q(p_1_in));
  LUT6 #(
    .INIT(64'hFFFFFFFF00800000)) 
    cfg_step_i_1
       (.I0(\count_conf_reg_n_0_[3] ),
        .I1(\count_conf_reg_n_0_[1] ),
        .I2(\count_conf_reg_n_0_[2] ),
        .I3(\count_conf_reg_n_0_[0] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I5(in13),
        .O(cfg_step_i_1_n_0));
  FDCE #(
    .INIT(1'b0)) 
    cfg_step_reg
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(cfg_step_i_1_n_0),
        .Q(in13));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT4 #(
    .INIT(16'hFF40)) 
    conf_flag_i_1
       (.I0(\FSM_onehot_current_state[0]_i_2_n_0 ),
        .I1(in13),
        .I2(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I3(conf_flag),
        .O(conf_flag_i_1_n_0));
  FDCE #(
    .INIT(1'b0)) 
    conf_flag_reg
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(conf_flag_i_1_n_0),
        .Q(conf_flag));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'h0001FEFE)) 
    \count[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[6] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I4(\count_reg_n_0_[0] ),
        .O(\count[0]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h55545557AAA8AAA8)) 
    \count[1]_i_1 
       (.I0(\count_reg_n_0_[0] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[6] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I5(\count_reg_n_0_[1] ),
        .O(\count[1]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h707F8080)) 
    \count[2]_i_1 
       (.I0(\count_reg_n_0_[0] ),
        .I1(\count_reg_n_0_[1] ),
        .I2(cs_reg_i_2_n_0),
        .I3(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I4(\count_reg_n_0_[2] ),
        .O(\count[2]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h00000000BFFFAAAA)) 
    \count_conf[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\count_conf_reg_n_0_[2] ),
        .I2(\count_conf_reg_n_0_[1] ),
        .I3(\count_conf_reg_n_0_[3] ),
        .I4(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I5(\count_conf_reg_n_0_[0] ),
        .O(\count_conf[0]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h0000FFAABFAA0000)) 
    \count_conf[1]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\count_conf_reg_n_0_[2] ),
        .I2(\count_conf_reg_n_0_[3] ),
        .I3(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I4(\count_conf_reg_n_0_[1] ),
        .I5(\count_conf_reg_n_0_[0] ),
        .O(\count_conf[1]_i_1_n_0 ));
  LUT6 #(
    .INIT(64'h00FABA00FA00FA00)) 
    \count_conf[2]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\count_conf_reg_n_0_[3] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I3(\count_conf_reg_n_0_[2] ),
        .I4(\count_conf_reg_n_0_[0] ),
        .I5(\count_conf_reg_n_0_[1] ),
        .O(\count_conf[2]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'hFE)) 
    \count_conf[3]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[3] ),
        .O(count_conf));
  LUT6 #(
    .INIT(64'h0EA0E0E0E0E0E0E0)) 
    \count_conf[3]_i_2 
       (.I0(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[3] ),
        .I2(\count_conf_reg_n_0_[3] ),
        .I3(\count_conf_reg_n_0_[0] ),
        .I4(\count_conf_reg_n_0_[2] ),
        .I5(\count_conf_reg_n_0_[1] ),
        .O(\count_conf[3]_i_2_n_0 ));
  FDCE #(
    .INIT(1'b0)) 
    \count_conf_reg[0] 
       (.C(clk),
        .CE(count_conf),
        .CLR(rst),
        .D(\count_conf[0]_i_1_n_0 ),
        .Q(\count_conf_reg_n_0_[0] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_conf_reg[1] 
       (.C(clk),
        .CE(count_conf),
        .CLR(rst),
        .D(\count_conf[1]_i_1_n_0 ),
        .Q(\count_conf_reg_n_0_[1] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_conf_reg[2] 
       (.C(clk),
        .CE(count_conf),
        .CLR(rst),
        .D(\count_conf[2]_i_1_n_0 ),
        .Q(\count_conf_reg_n_0_[2] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_conf_reg[3] 
       (.C(clk),
        .CE(count_conf),
        .CLR(rst),
        .D(\count_conf[3]_i_2_n_0 ),
        .Q(\count_conf_reg_n_0_[3] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_reg[0] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\count[0]_i_1_n_0 ),
        .Q(\count_reg_n_0_[0] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_reg[1] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\count[1]_i_1_n_0 ),
        .Q(\count_reg_n_0_[1] ));
  FDCE #(
    .INIT(1'b0)) 
    \count_reg[2] 
       (.C(clk),
        .CE(1'b1),
        .CLR(rst),
        .D(\count[2]_i_1_n_0 ),
        .Q(\count_reg_n_0_[2] ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    cs_reg
       (.CLR(1'b0),
        .D(\FSM_onehot_current_state_reg_n_0_[0] ),
        .G(cs_reg_i_1_n_0),
        .GE(1'b1),
        .Q(cs));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    cs_reg_i_1
       (.I0(\FSM_onehot_current_state_reg_n_0_[0] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[2] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[1] ),
        .I3(cs_reg_i_2_n_0),
        .I4(\FSM_onehot_current_state_reg_n_0_[4] ),
        .O(cs_reg_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT3 #(
    .INIT(8'hFE)) 
    cs_reg_i_2
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[5] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[6] ),
        .O(cs_reg_i_2_n_0));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[0] 
       (.CLR(1'b0),
        .D(\data1_reg[0]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[0]));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[1]),
        .O(\data1_reg[0]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[1] 
       (.CLR(1'b0),
        .D(\data1_reg[1]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[1]));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[1]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[2]),
        .O(\data1_reg[1]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[2] 
       (.CLR(1'b0),
        .D(\data1_reg[2]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[2]));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[2]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[3]),
        .O(\data1_reg[2]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[3] 
       (.CLR(1'b0),
        .D(\data1_reg[3]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[3]));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[3]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[4]),
        .O(\data1_reg[3]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[4] 
       (.CLR(1'b0),
        .D(\data1_reg[4]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[4]));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[4]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[5]),
        .O(\data1_reg[4]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[5] 
       (.CLR(1'b0),
        .D(\data1_reg[5]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[5]));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[5]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[6]),
        .O(\data1_reg[5]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[6] 
       (.CLR(1'b0),
        .D(\data1_reg[6]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[6]));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[6]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(in12[7]),
        .O(\data1_reg[6]_i_1_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    \data1_reg[7] 
       (.CLR(1'b0),
        .D(\data1_reg[7]_i_1_n_0 ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data1[7]));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'hE0)) 
    \data1_reg[7]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(\data_reg_reg_n_0_[7] ),
        .O(\data1_reg[7]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair9" *) 
  LUT3 #(
    .INIT(8'hFE)) 
    \data1_reg[7]_i_2 
       (.I0(\FSM_onehot_current_state_reg_n_0_[9] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[8] ),
        .I2(\FSM_onehot_current_state_reg_n_0_[0] ),
        .O(\data1_reg[7]_i_2_n_0 ));
  (* XILINX_LEGACY_PRIM = "LD" *) 
  (* XILINX_TRANSFORM_PINMAP = "VCC:GE GND:CLR" *) 
  LDCE #(
    .INIT(1'b0)) 
    data_ready_reg
       (.CLR(1'b0),
        .D(\FSM_onehot_current_state_reg_n_0_[8] ),
        .G(\data1_reg[7]_i_2_n_0 ),
        .GE(1'b1),
        .Q(data_ready));
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[0]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(MISO),
        .O(\data_reg[0]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair17" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[1]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[1]),
        .O(\data_reg[1]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair17" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[2]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[2]),
        .O(\data_reg[2]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair16" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[3]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[3]),
        .O(\data_reg[3]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair16" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[4]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[4]),
        .O(\data_reg[4]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[5]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[5]),
        .O(\data_reg[5]_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair15" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[6]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[6]),
        .O(\data_reg[6]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'hE)) 
    \data_reg[7]_i_1 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(\FSM_onehot_current_state_reg_n_0_[0] ),
        .O(data_reg));
  (* SOFT_HLUTNM = "soft_lutpair11" *) 
  LUT2 #(
    .INIT(4'h8)) 
    \data_reg[7]_i_2 
       (.I0(\FSM_onehot_current_state_reg_n_0_[7] ),
        .I1(in12[7]),
        .O(\data_reg[7]_i_2_n_0 ));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[0] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[0]_i_1_n_0 ),
        .Q(in12[1]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[1] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[1]_i_1_n_0 ),
        .Q(in12[2]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[2] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[2]_i_1_n_0 ),
        .Q(in12[3]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[3] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[3]_i_1_n_0 ),
        .Q(in12[4]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[4] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[4]_i_1_n_0 ),
        .Q(in12[5]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[5] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[5]_i_1_n_0 ),
        .Q(in12[6]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[6] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[6]_i_1_n_0 ),
        .Q(in12[7]));
  FDCE #(
    .INIT(1'b0)) 
    \data_reg_reg[7] 
       (.C(clk),
        .CE(data_reg),
        .CLR(rst),
        .D(\data_reg[7]_i_2_n_0 ),
        .Q(\data_reg_reg_n_0_[7] ));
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
