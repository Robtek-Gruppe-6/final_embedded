// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Tue Dec  1 23:14:27 2026
// Host        : ChristofferBJ running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_bram_writer_0_0/system_bram_writer_0_0_sim_netlist.v
// Design      : system_bram_writer_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "system_bram_writer_0_0,bram_writer,{}" *) (* DowngradeIPIdentifiedWarnings = "yes" *) (* IP_DEFINITION_SOURCE = "module_ref" *) 
(* X_CORE_INFO = "bram_writer,Vivado 2026.1" *) 
(* NotValidForBitStream *)
module system_bram_writer_0_0
   (clk,
    rst,
    rec_active,
    imu_data,
    data_valid,
    bram_clk,
    bram_en,
    bram_we,
    bram_addr,
    bram_din);
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 clk CLK" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0" *) input clk;
  (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 rst RST" *) (* X_INTERFACE_MODE = "slave" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME rst, POLARITY ACTIVE_LOW, INSERT_VIP 0" *) input rst;
  input rec_active;
  input [7:0]imu_data;
  input data_valid;
  (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 bram_clk CLK" *) (* X_INTERFACE_MODE = "master" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME bram_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN system_bram_writer_0_0_bram_clk, INSERT_VIP 0" *) output bram_clk;
  output bram_en;
  output [3:0]bram_we;
  output [31:0]bram_addr;
  output [31:0]bram_din;

  wire \<const0> ;
  wire \<const1> ;
  wire [31:2]\^bram_addr ;
  wire [7:0]\^bram_din ;
  wire [0:0]\^bram_we ;
  wire clk;
  wire data_valid;
  wire [7:0]imu_data;
  wire rec_active;
  wire rst;

  assign bram_addr[31:2] = \^bram_addr [31:2];
  assign bram_addr[1] = \<const0> ;
  assign bram_addr[0] = \<const0> ;
  assign bram_clk = clk;
  assign bram_din[31] = \<const0> ;
  assign bram_din[30] = \<const0> ;
  assign bram_din[29] = \<const0> ;
  assign bram_din[28] = \<const0> ;
  assign bram_din[27] = \<const0> ;
  assign bram_din[26] = \<const0> ;
  assign bram_din[25] = \<const0> ;
  assign bram_din[24] = \<const0> ;
  assign bram_din[23] = \<const0> ;
  assign bram_din[22] = \<const0> ;
  assign bram_din[21] = \<const0> ;
  assign bram_din[20] = \<const0> ;
  assign bram_din[19] = \<const0> ;
  assign bram_din[18] = \<const0> ;
  assign bram_din[17] = \<const0> ;
  assign bram_din[16] = \<const0> ;
  assign bram_din[15] = \<const0> ;
  assign bram_din[14] = \<const0> ;
  assign bram_din[13] = \<const0> ;
  assign bram_din[12] = \<const0> ;
  assign bram_din[11] = \<const0> ;
  assign bram_din[10] = \<const0> ;
  assign bram_din[9] = \<const0> ;
  assign bram_din[8] = \<const0> ;
  assign bram_din[7:0] = \^bram_din [7:0];
  assign bram_en = \<const1> ;
  assign bram_we[3] = \^bram_we [0];
  assign bram_we[2] = \^bram_we [0];
  assign bram_we[1] = \^bram_we [0];
  assign bram_we[0] = \^bram_we [0];
  GND GND
       (.G(\<const0> ));
  VCC VCC
       (.P(\<const1> ));
  system_bram_writer_0_0_bram_writer inst
       (.bram_addr(\^bram_addr ),
        .bram_din(\^bram_din ),
        .bram_we(\^bram_we ),
        .clk(clk),
        .data_valid(data_valid),
        .imu_data(imu_data),
        .rec_active(rec_active),
        .rst(rst));
endmodule

(* ORIG_REF_NAME = "bram_writer" *) 
module system_bram_writer_0_0_bram_writer
   (bram_addr,
    bram_din,
    bram_we,
    clk,
    rst,
    imu_data,
    data_valid,
    rec_active);
  output [29:0]bram_addr;
  output [7:0]bram_din;
  output [0:0]bram_we;
  input clk;
  input rst;
  input [7:0]imu_data;
  input data_valid;
  input rec_active;

  wire [31:0]addr_cnt;
  wire addr_cnt00_out;
  wire \addr_cnt[0]_i_1_n_0 ;
  wire \addr_cnt[31]_i_10_n_0 ;
  wire \addr_cnt[31]_i_11_n_0 ;
  wire \addr_cnt[31]_i_12_n_0 ;
  wire \addr_cnt[31]_i_1_n_0 ;
  wire \addr_cnt[31]_i_5_n_0 ;
  wire \addr_cnt[31]_i_6_n_0 ;
  wire \addr_cnt[31]_i_7_n_0 ;
  wire \addr_cnt[31]_i_8_n_0 ;
  wire \addr_cnt[31]_i_9_n_0 ;
  wire [31:1]addr_cnt_0;
  wire \addr_cnt_reg[12]_i_2_n_0 ;
  wire \addr_cnt_reg[12]_i_2_n_1 ;
  wire \addr_cnt_reg[12]_i_2_n_2 ;
  wire \addr_cnt_reg[12]_i_2_n_3 ;
  wire \addr_cnt_reg[16]_i_2_n_0 ;
  wire \addr_cnt_reg[16]_i_2_n_1 ;
  wire \addr_cnt_reg[16]_i_2_n_2 ;
  wire \addr_cnt_reg[16]_i_2_n_3 ;
  wire \addr_cnt_reg[20]_i_2_n_0 ;
  wire \addr_cnt_reg[20]_i_2_n_1 ;
  wire \addr_cnt_reg[20]_i_2_n_2 ;
  wire \addr_cnt_reg[20]_i_2_n_3 ;
  wire \addr_cnt_reg[24]_i_2_n_0 ;
  wire \addr_cnt_reg[24]_i_2_n_1 ;
  wire \addr_cnt_reg[24]_i_2_n_2 ;
  wire \addr_cnt_reg[24]_i_2_n_3 ;
  wire \addr_cnt_reg[28]_i_2_n_0 ;
  wire \addr_cnt_reg[28]_i_2_n_1 ;
  wire \addr_cnt_reg[28]_i_2_n_2 ;
  wire \addr_cnt_reg[28]_i_2_n_3 ;
  wire \addr_cnt_reg[31]_i_4_n_2 ;
  wire \addr_cnt_reg[31]_i_4_n_3 ;
  wire \addr_cnt_reg[4]_i_2_n_0 ;
  wire \addr_cnt_reg[4]_i_2_n_1 ;
  wire \addr_cnt_reg[4]_i_2_n_2 ;
  wire \addr_cnt_reg[4]_i_2_n_3 ;
  wire \addr_cnt_reg[8]_i_2_n_0 ;
  wire \addr_cnt_reg[8]_i_2_n_1 ;
  wire \addr_cnt_reg[8]_i_2_n_2 ;
  wire \addr_cnt_reg[8]_i_2_n_3 ;
  wire [0:0]addr_reg;
  wire [29:0]bram_addr;
  wire [7:0]bram_din;
  wire [0:0]bram_we;
  wire clk;
  wire [31:1]data0;
  wire data_valid;
  wire [7:0]imu_data;
  wire rec_active;
  wire rec_prev;
  wire rec_prev_i_1_n_0;
  wire rst;
  wire we_reg_i_1_n_0;
  wire [3:2]\NLW_addr_cnt_reg[31]_i_4_CO_UNCONNECTED ;
  wire [3:3]\NLW_addr_cnt_reg[31]_i_4_O_UNCONNECTED ;

  LUT5 #(
    .INIT(32'h0000FFFE)) 
    \addr_cnt[0]_i_1 
       (.I0(\addr_cnt[31]_i_5_n_0 ),
        .I1(\addr_cnt[31]_i_6_n_0 ),
        .I2(\addr_cnt[31]_i_7_n_0 ),
        .I3(\addr_cnt[31]_i_8_n_0 ),
        .I4(addr_cnt[0]),
        .O(\addr_cnt[0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[10]_i_1 
       (.I0(data0[10]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[10]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[11]_i_1 
       (.I0(data0[11]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[11]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[12]_i_1 
       (.I0(data0[12]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[12]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[13]_i_1 
       (.I0(data0[13]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[13]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[14]_i_1 
       (.I0(data0[14]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[14]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[15]_i_1 
       (.I0(data0[15]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[15]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[16]_i_1 
       (.I0(data0[16]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[16]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[17]_i_1 
       (.I0(data0[17]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[17]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[18]_i_1 
       (.I0(data0[18]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[18]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[19]_i_1 
       (.I0(data0[19]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[19]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[1]_i_1 
       (.I0(data0[1]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[1]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[20]_i_1 
       (.I0(data0[20]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[20]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[21]_i_1 
       (.I0(data0[21]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[21]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[22]_i_1 
       (.I0(data0[22]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[22]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[23]_i_1 
       (.I0(data0[23]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[23]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[24]_i_1 
       (.I0(data0[24]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[24]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[25]_i_1 
       (.I0(data0[25]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[25]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[26]_i_1 
       (.I0(data0[26]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[26]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[27]_i_1 
       (.I0(data0[27]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[27]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[28]_i_1 
       (.I0(data0[28]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[28]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[29]_i_1 
       (.I0(data0[29]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[29]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[2]_i_1 
       (.I0(data0[2]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[2]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[30]_i_1 
       (.I0(data0[30]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[30]));
  LUT3 #(
    .INIT(8'hBA)) 
    \addr_cnt[31]_i_1 
       (.I0(rst),
        .I1(rec_prev),
        .I2(rec_active),
        .O(\addr_cnt[31]_i_1_n_0 ));
  LUT4 #(
    .INIT(16'hFFFE)) 
    \addr_cnt[31]_i_10 
       (.I0(addr_cnt[2]),
        .I1(addr_cnt[28]),
        .I2(addr_cnt[31]),
        .I3(addr_cnt[29]),
        .O(\addr_cnt[31]_i_10_n_0 ));
  LUT4 #(
    .INIT(16'h7FFF)) 
    \addr_cnt[31]_i_11 
       (.I0(addr_cnt[5]),
        .I1(addr_cnt[4]),
        .I2(addr_cnt[7]),
        .I3(addr_cnt[6]),
        .O(\addr_cnt[31]_i_11_n_0 ));
  LUT4 #(
    .INIT(16'hFFFE)) 
    \addr_cnt[31]_i_12 
       (.I0(addr_cnt[18]),
        .I1(addr_cnt[19]),
        .I2(addr_cnt[16]),
        .I3(addr_cnt[17]),
        .O(\addr_cnt[31]_i_12_n_0 ));
  LUT2 #(
    .INIT(4'h8)) 
    \addr_cnt[31]_i_2 
       (.I0(data_valid),
        .I1(rec_active),
        .O(addr_cnt00_out));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[31]_i_3 
       (.I0(data0[31]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[31]));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    \addr_cnt[31]_i_5 
       (.I0(addr_cnt[13]),
        .I1(addr_cnt[12]),
        .I2(addr_cnt[15]),
        .I3(addr_cnt[14]),
        .I4(\addr_cnt[31]_i_9_n_0 ),
        .O(\addr_cnt[31]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFFFE)) 
    \addr_cnt[31]_i_6 
       (.I0(addr_cnt[26]),
        .I1(addr_cnt[27]),
        .I2(addr_cnt[24]),
        .I3(addr_cnt[25]),
        .I4(\addr_cnt[31]_i_10_n_0 ),
        .O(\addr_cnt[31]_i_6_n_0 ));
  LUT5 #(
    .INIT(32'hFFFF7FFF)) 
    \addr_cnt[31]_i_7 
       (.I0(addr_cnt[1]),
        .I1(addr_cnt[3]),
        .I2(addr_cnt[9]),
        .I3(addr_cnt[0]),
        .I4(\addr_cnt[31]_i_11_n_0 ),
        .O(\addr_cnt[31]_i_7_n_0 ));
  LUT5 #(
    .INIT(32'hFFFFFEFF)) 
    \addr_cnt[31]_i_8 
       (.I0(addr_cnt[21]),
        .I1(addr_cnt[20]),
        .I2(addr_cnt[30]),
        .I3(addr_cnt[8]),
        .I4(\addr_cnt[31]_i_12_n_0 ),
        .O(\addr_cnt[31]_i_8_n_0 ));
  LUT4 #(
    .INIT(16'hFFFE)) 
    \addr_cnt[31]_i_9 
       (.I0(addr_cnt[10]),
        .I1(addr_cnt[11]),
        .I2(addr_cnt[23]),
        .I3(addr_cnt[22]),
        .O(\addr_cnt[31]_i_9_n_0 ));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[3]_i_1 
       (.I0(data0[3]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[3]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[4]_i_1 
       (.I0(data0[4]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[4]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[5]_i_1 
       (.I0(data0[5]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[5]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[6]_i_1 
       (.I0(data0[6]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[6]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[7]_i_1 
       (.I0(data0[7]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[7]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[8]_i_1 
       (.I0(data0[8]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[8]));
  LUT5 #(
    .INIT(32'hAAAAAAA8)) 
    \addr_cnt[9]_i_1 
       (.I0(data0[9]),
        .I1(\addr_cnt[31]_i_5_n_0 ),
        .I2(\addr_cnt[31]_i_6_n_0 ),
        .I3(\addr_cnt[31]_i_7_n_0 ),
        .I4(\addr_cnt[31]_i_8_n_0 ),
        .O(addr_cnt_0[9]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[0] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(\addr_cnt[0]_i_1_n_0 ),
        .Q(addr_cnt[0]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[10] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[10]),
        .Q(addr_cnt[10]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[11] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[11]),
        .Q(addr_cnt[11]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[12] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[12]),
        .Q(addr_cnt[12]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[12]_i_2 
       (.CI(\addr_cnt_reg[8]_i_2_n_0 ),
        .CO({\addr_cnt_reg[12]_i_2_n_0 ,\addr_cnt_reg[12]_i_2_n_1 ,\addr_cnt_reg[12]_i_2_n_2 ,\addr_cnt_reg[12]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[12:9]),
        .S(addr_cnt[12:9]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[13] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[13]),
        .Q(addr_cnt[13]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[14] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[14]),
        .Q(addr_cnt[14]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[15] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[15]),
        .Q(addr_cnt[15]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[16] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[16]),
        .Q(addr_cnt[16]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[16]_i_2 
       (.CI(\addr_cnt_reg[12]_i_2_n_0 ),
        .CO({\addr_cnt_reg[16]_i_2_n_0 ,\addr_cnt_reg[16]_i_2_n_1 ,\addr_cnt_reg[16]_i_2_n_2 ,\addr_cnt_reg[16]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[16:13]),
        .S(addr_cnt[16:13]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[17] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[17]),
        .Q(addr_cnt[17]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[18] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[18]),
        .Q(addr_cnt[18]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[19] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[19]),
        .Q(addr_cnt[19]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[1] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[1]),
        .Q(addr_cnt[1]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[20] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[20]),
        .Q(addr_cnt[20]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[20]_i_2 
       (.CI(\addr_cnt_reg[16]_i_2_n_0 ),
        .CO({\addr_cnt_reg[20]_i_2_n_0 ,\addr_cnt_reg[20]_i_2_n_1 ,\addr_cnt_reg[20]_i_2_n_2 ,\addr_cnt_reg[20]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[20:17]),
        .S(addr_cnt[20:17]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[21] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[21]),
        .Q(addr_cnt[21]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[22] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[22]),
        .Q(addr_cnt[22]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[23] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[23]),
        .Q(addr_cnt[23]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[24] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[24]),
        .Q(addr_cnt[24]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[24]_i_2 
       (.CI(\addr_cnt_reg[20]_i_2_n_0 ),
        .CO({\addr_cnt_reg[24]_i_2_n_0 ,\addr_cnt_reg[24]_i_2_n_1 ,\addr_cnt_reg[24]_i_2_n_2 ,\addr_cnt_reg[24]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[24:21]),
        .S(addr_cnt[24:21]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[25] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[25]),
        .Q(addr_cnt[25]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[26] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[26]),
        .Q(addr_cnt[26]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[27] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[27]),
        .Q(addr_cnt[27]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[28] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[28]),
        .Q(addr_cnt[28]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[28]_i_2 
       (.CI(\addr_cnt_reg[24]_i_2_n_0 ),
        .CO({\addr_cnt_reg[28]_i_2_n_0 ,\addr_cnt_reg[28]_i_2_n_1 ,\addr_cnt_reg[28]_i_2_n_2 ,\addr_cnt_reg[28]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[28:25]),
        .S(addr_cnt[28:25]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[29] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[29]),
        .Q(addr_cnt[29]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[2] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[2]),
        .Q(addr_cnt[2]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[30] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[30]),
        .Q(addr_cnt[30]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[31] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[31]),
        .Q(addr_cnt[31]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[31]_i_4 
       (.CI(\addr_cnt_reg[28]_i_2_n_0 ),
        .CO({\NLW_addr_cnt_reg[31]_i_4_CO_UNCONNECTED [3:2],\addr_cnt_reg[31]_i_4_n_2 ,\addr_cnt_reg[31]_i_4_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O({\NLW_addr_cnt_reg[31]_i_4_O_UNCONNECTED [3],data0[31:29]}),
        .S({1'b0,addr_cnt[31:29]}));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[3] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[3]),
        .Q(addr_cnt[3]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[4] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[4]),
        .Q(addr_cnt[4]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[4]_i_2 
       (.CI(1'b0),
        .CO({\addr_cnt_reg[4]_i_2_n_0 ,\addr_cnt_reg[4]_i_2_n_1 ,\addr_cnt_reg[4]_i_2_n_2 ,\addr_cnt_reg[4]_i_2_n_3 }),
        .CYINIT(addr_cnt[0]),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[4:1]),
        .S(addr_cnt[4:1]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[5] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[5]),
        .Q(addr_cnt[5]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[6] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[6]),
        .Q(addr_cnt[6]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[7] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[7]),
        .Q(addr_cnt[7]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[8] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[8]),
        .Q(addr_cnt[8]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \addr_cnt_reg[8]_i_2 
       (.CI(\addr_cnt_reg[4]_i_2_n_0 ),
        .CO({\addr_cnt_reg[8]_i_2_n_0 ,\addr_cnt_reg[8]_i_2_n_1 ,\addr_cnt_reg[8]_i_2_n_2 ,\addr_cnt_reg[8]_i_2_n_3 }),
        .CYINIT(1'b0),
        .DI({1'b0,1'b0,1'b0,1'b0}),
        .O(data0[8:5]),
        .S(addr_cnt[8:5]));
  FDRE #(
    .INIT(1'b0)) 
    \addr_cnt_reg[9] 
       (.C(clk),
        .CE(addr_cnt00_out),
        .D(addr_cnt_0[9]),
        .Q(addr_cnt[9]),
        .R(\addr_cnt[31]_i_1_n_0 ));
  LUT3 #(
    .INIT(8'h80)) 
    \addr_reg[29]_i_1 
       (.I0(data_valid),
        .I1(rec_prev),
        .I2(rec_active),
        .O(addr_reg));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[0] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[0]),
        .Q(bram_addr[0]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[10] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[10]),
        .Q(bram_addr[10]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[11] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[11]),
        .Q(bram_addr[11]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[12] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[12]),
        .Q(bram_addr[12]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[13] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[13]),
        .Q(bram_addr[13]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[14] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[14]),
        .Q(bram_addr[14]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[15] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[15]),
        .Q(bram_addr[15]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[16] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[16]),
        .Q(bram_addr[16]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[17] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[17]),
        .Q(bram_addr[17]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[18] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[18]),
        .Q(bram_addr[18]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[19] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[19]),
        .Q(bram_addr[19]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[1] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[1]),
        .Q(bram_addr[1]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[20] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[20]),
        .Q(bram_addr[20]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[21] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[21]),
        .Q(bram_addr[21]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[22] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[22]),
        .Q(bram_addr[22]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[23] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[23]),
        .Q(bram_addr[23]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[24] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[24]),
        .Q(bram_addr[24]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[25] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[25]),
        .Q(bram_addr[25]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[26] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[26]),
        .Q(bram_addr[26]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[27] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[27]),
        .Q(bram_addr[27]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[28] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[28]),
        .Q(bram_addr[28]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[29] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[29]),
        .Q(bram_addr[29]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[2] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[2]),
        .Q(bram_addr[2]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[3] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[3]),
        .Q(bram_addr[3]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[4] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[4]),
        .Q(bram_addr[4]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[5] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[5]),
        .Q(bram_addr[5]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[6] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[6]),
        .Q(bram_addr[6]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[7] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[7]),
        .Q(bram_addr[7]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[8] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[8]),
        .Q(bram_addr[8]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \addr_reg_reg[9] 
       (.C(clk),
        .CE(addr_reg),
        .D(addr_cnt[9]),
        .Q(bram_addr[9]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[0] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[0]),
        .Q(bram_din[0]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[1] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[1]),
        .Q(bram_din[1]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[2] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[2]),
        .Q(bram_din[2]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[3] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[3]),
        .Q(bram_din[3]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[4] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[4]),
        .Q(bram_din[4]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[5] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[5]),
        .Q(bram_din[5]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[6] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[6]),
        .Q(bram_din[6]),
        .R(rst));
  FDRE #(
    .INIT(1'b0)) 
    \data_reg_reg[7] 
       (.C(clk),
        .CE(addr_reg),
        .D(imu_data[7]),
        .Q(bram_din[7]),
        .R(rst));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT2 #(
    .INIT(4'h2)) 
    rec_prev_i_1
       (.I0(rec_active),
        .I1(rst),
        .O(rec_prev_i_1_n_0));
  FDRE #(
    .INIT(1'b0)) 
    rec_prev_reg
       (.C(clk),
        .CE(1'b1),
        .D(rec_prev_i_1_n_0),
        .Q(rec_prev),
        .R(1'b0));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT4 #(
    .INIT(16'h0080)) 
    we_reg_i_1
       (.I0(data_valid),
        .I1(rec_active),
        .I2(rec_prev),
        .I3(rst),
        .O(we_reg_i_1_n_0));
  FDRE #(
    .INIT(1'b0)) 
    we_reg_reg
       (.C(clk),
        .CE(1'b1),
        .D(we_reg_i_1_n_0),
        .Q(bram_we),
        .R(1'b0));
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
