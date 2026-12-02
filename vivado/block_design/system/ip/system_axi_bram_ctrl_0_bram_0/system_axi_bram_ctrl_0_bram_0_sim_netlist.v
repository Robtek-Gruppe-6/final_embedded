// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Thu Nov 26 11:31:28 2026
// Host        : ChristofferBJ running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim -rename_top system_axi_bram_ctrl_0_bram_0 -prefix
//               system_axi_bram_ctrl_0_bram_0_ system_axi_bram_ctrl_0_bram_0_sim_netlist.v
// Design      : system_axi_bram_ctrl_0_bram_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "system_axi_bram_ctrl_0_bram_0,blk_mem_gen_v8_4_13,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_13,Vivado 2026.1" *) 
(* NotValidForBitStream *)
module system_axi_bram_ctrl_0_bram_0
   (clka,
    rsta,
    ena,
    wea,
    addra,
    dina,
    douta,
    clkb,
    rstb,
    enb,
    web,
    addrb,
    dinb,
    doutb,
    rsta_busy,
    rstb_busy);
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA CLK" *) (* x_interface_mode = "slave BRAM_PORTA" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTA, MEM_ADDRESS_MODE BYTE_ADDRESS, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE BRAM_CTRL, READ_WRITE_MODE READ_WRITE, READ_LATENCY 1" *) input clka;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA RST" *) input rsta;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA EN" *) input ena;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [3:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [31:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [31:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DOUT" *) output [31:0]douta;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_mode = "slave BRAM_PORTB" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_ADDRESS_MODE BYTE_ADDRESS, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE BRAM_CTRL, READ_WRITE_MODE READ_WRITE, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB RST" *) input rstb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB WE" *) input [3:0]web;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [31:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DIN" *) input [31:0]dinb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [31:0]doutb;
  output rsta_busy;
  output rstb_busy;

  wire [31:0]addra;
  wire [31:0]addrb;
  wire clka;
  wire clkb;
  wire [31:0]dina;
  wire [31:0]dinb;
  wire [31:0]douta;
  wire [31:0]doutb;
  wire ena;
  wire enb;
  wire rsta;
  wire rsta_busy;
  wire rstb;
  wire rstb_busy;
  wire [3:0]wea;
  wire [3:0]web;
  wire NLW_U0_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_arready_UNCONNECTED;
  wire NLW_U0_s_axi_awready_UNCONNECTED;
  wire NLW_U0_s_axi_bvalid_UNCONNECTED;
  wire NLW_U0_s_axi_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_rlast_UNCONNECTED;
  wire NLW_U0_s_axi_rvalid_UNCONNECTED;
  wire NLW_U0_s_axi_sbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_wready_UNCONNECTED;
  wire NLW_U0_sbiterr_UNCONNECTED;
  wire [31:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "32" *) 
  (* C_ADDRB_WIDTH = "32" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "8" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "0" *) 
  (* C_COUNT_36K_BRAM = "2" *) 
  (* C_CTRL_ECC_ALGO = "NONE" *) 
  (* C_DEFAULT_DATA = "0" *) 
  (* C_DISABLE_WARN_BHV_COLL = "0" *) 
  (* C_DISABLE_WARN_BHV_RANGE = "0" *) 
  (* C_ELABORATION_DIR = "./" *) 
  (* C_ENABLE_32BIT_ADDRESS = "1" *) 
  (* C_EN_DEEPSLEEP_PIN = "0" *) 
  (* C_EN_ECC_PIPE = "0" *) 
  (* C_EN_RDADDRA_CHG = "0" *) 
  (* C_EN_RDADDRB_CHG = "0" *) 
  (* C_EN_SAFETY_CKT = "1" *) 
  (* C_EN_SHUTDOWN_PIN = "0" *) 
  (* C_EN_SLEEP_PIN = "0" *) 
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     10.7492 mW" *) 
  (* C_FAMILY = "zynq" *) 
  (* C_HAS_AXI_ID = "0" *) 
  (* C_HAS_ENA = "1" *) 
  (* C_HAS_ENB = "1" *) 
  (* C_HAS_INJECTERR = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_REGCEA = "0" *) 
  (* C_HAS_REGCEB = "0" *) 
  (* C_HAS_RSTA = "1" *) 
  (* C_HAS_RSTB = "1" *) 
  (* C_HAS_SOFTECC_INPUT_REGS_A = "0" *) 
  (* C_HAS_SOFTECC_OUTPUT_REGS_B = "0" *) 
  (* C_INITA_VAL = "0" *) 
  (* C_INITB_VAL = "0" *) 
  (* C_INIT_FILE = "NONE" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEMORY_OPTIMIZATION = "1" *) 
  (* C_MEM_TYPE = "2" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "2048" *) 
  (* C_READ_DEPTH_B = "2048" *) 
  (* C_READ_LATENCY_A = "1" *) 
  (* C_READ_LATENCY_B = "1" *) 
  (* C_READ_WIDTH_A = "32" *) 
  (* C_READ_WIDTH_B = "32" *) 
  (* C_RSTRAM_A = "0" *) 
  (* C_RSTRAM_B = "0" *) 
  (* C_RST_PRIORITY_A = "CE" *) 
  (* C_RST_PRIORITY_B = "CE" *) 
  (* C_SIM_COLLISION_CHECK = "ALL" *) 
  (* C_USE_BRAM_BLOCK = "1" *) 
  (* C_USE_BYTE_WEA = "1" *) 
  (* C_USE_BYTE_WEB = "1" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "4" *) 
  (* C_WEB_WIDTH = "4" *) 
  (* C_WRITE_DEPTH_A = "2048" *) 
  (* C_WRITE_DEPTH_B = "2048" *) 
  (* C_WRITE_MODE_A = "WRITE_FIRST" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "32" *) 
  (* C_WRITE_WIDTH_B = "32" *) 
  (* C_XDEVICEFAMILY = "zynq" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  system_axi_bram_ctrl_0_bram_0_blk_mem_gen_v8_4_13 U0
       (.addra({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,addra[12:2],1'b0,1'b0}),
        .addrb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,addrb[12:2],1'b0,1'b0}),
        .clka(clka),
        .clkb(clkb),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb(dinb),
        .douta(douta),
        .doutb(doutb),
        .eccpipece(1'b0),
        .ena(ena),
        .enb(enb),
        .injectdbiterr(1'b0),
        .injectsbiterr(1'b0),
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[31:0]),
        .regcea(1'b1),
        .regceb(1'b1),
        .rsta(rsta),
        .rsta_busy(rsta_busy),
        .rstb(rstb),
        .rstb_busy(rstb_busy),
        .s_aclk(1'b0),
        .s_aresetn(1'b0),
        .s_axi_araddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arburst({1'b0,1'b0}),
        .s_axi_arid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arready(NLW_U0_s_axi_arready_UNCONNECTED),
        .s_axi_arsize({1'b0,1'b0,1'b0}),
        .s_axi_arvalid(1'b0),
        .s_axi_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awburst({1'b0,1'b0}),
        .s_axi_awid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awready(NLW_U0_s_axi_awready_UNCONNECTED),
        .s_axi_awsize({1'b0,1'b0,1'b0}),
        .s_axi_awvalid(1'b0),
        .s_axi_bid(NLW_U0_s_axi_bid_UNCONNECTED[3:0]),
        .s_axi_bready(1'b0),
        .s_axi_bresp(NLW_U0_s_axi_bresp_UNCONNECTED[1:0]),
        .s_axi_bvalid(NLW_U0_s_axi_bvalid_UNCONNECTED),
        .s_axi_dbiterr(NLW_U0_s_axi_dbiterr_UNCONNECTED),
        .s_axi_injectdbiterr(1'b0),
        .s_axi_injectsbiterr(1'b0),
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[31:0]),
        .s_axi_rdata(NLW_U0_s_axi_rdata_UNCONNECTED[31:0]),
        .s_axi_rid(NLW_U0_s_axi_rid_UNCONNECTED[3:0]),
        .s_axi_rlast(NLW_U0_s_axi_rlast_UNCONNECTED),
        .s_axi_rready(1'b0),
        .s_axi_rresp(NLW_U0_s_axi_rresp_UNCONNECTED[1:0]),
        .s_axi_rvalid(NLW_U0_s_axi_rvalid_UNCONNECTED),
        .s_axi_sbiterr(NLW_U0_s_axi_sbiterr_UNCONNECTED),
        .s_axi_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wlast(1'b0),
        .s_axi_wready(NLW_U0_s_axi_wready_UNCONNECTED),
        .s_axi_wstrb({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wvalid(1'b0),
        .sbiterr(NLW_U0_sbiterr_UNCONNECTED),
        .shutdown(1'b0),
        .sleep(1'b0),
        .wea(wea),
        .web(web));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2026.1"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
kZgFhM2d/jlaPzxpf6XHBAvY3udA2n90sVrL5ios3dCU6DHMG01BptGv7AEkMGv1nBWc9wOv8Ao5
MO+RYUWfJloAgvE9oz3EJHrmhQHk1oDdQ/EpnejIRbEZCjmfHUEI21gyKS6oLdkyx2gHs3HX+wks
75MnE8jDP5XEe0wRk70=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
CotVlRfEkpF8whBUKgocdcjhKyrcMEGPZvHkGVHISj+GCXwa3Gdeme07eFJpz/ZotBRm0H+nvk9U
c+cu76zAYcGZA4BB8k5S5CN9te+cdcMud4cLzxM3NWHdGuMLRnzIf+YH7ADhhyN/3GRT3GlBC9un
8gg46/rnawNHyJnmhY8sUwhYJFSC6Zp+YpCreJEMMsSSR0D4CM0VZx3eT8IWhFsOz6ekLOhifcRk
JdWdOdywGnTqpOq97/LmRPbfEGBiYB5YDEex+rP8S+WkdfZSRXRcMfIMDifCL2F9vyvALaXXU/HK
kczWE+R+OoMRMGX7ipHLpx7Q08Lk2uu9pJiE9Q==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
tZnJNN2Qmv8npxJcsUh1oNo5AcwWv4Go3b6+WqtB8cYERd3tAiuYpzM9E8x0/NSOgU2lO+XGGWqL
PXOFRGE6+vT9Uw+MMZ7IhiFhNUxakIUv/kmA/Kpo9+5Y8aWN581krtWN9KT8/ccdMg7//qZ5aT8D
c323EB+407vCn2c62Ug=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
KKZGVVr56cxydgpa10+BIppw9vsPylE78OMiTW7WTk1ML6QnGGk6Ufm83Q5BYCGjf79wKt+EDVr2
Faz5O4p7NqDjYc+6UH+r3tYhzg8ax3QQ/lL0h4ROXjjznYZN4GT3jpmEVd5M9uz0VZRUklNggvzs
aHgFve9gt7F5cG1cwxr+CFWUfKcsH6XCTrNM3UP1/Ye33LxT6qzhZVuCb4w1zybXO9K1HZRARNeE
XmaMeB1MHLiswqCVSWCi3ahqMoTIL8Nkwb7LISvYxN88qxMca/sR/Y59W48DrGDRBBzZ48hIpVXK
9wpPb6wF5zA03FsVqRSc5JxQzfKhTSxAnXSVMA==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
ywVnQUL8hRlFZUGP9Kpsx7UfX2m6K2oMp1dIrzsl1e7ahG0jDMr0uZjciYiQvVpl++f7jBR3qTGo
/E63+MEs3aH3oSmrd0H/Etz+j2FU3ASZNwvS98uACXUBPzAeEwFUuJ9/8jqLJsiNybXigf8spDDy
xB/JnUfJl4/mmyClxySXyscK3aOnErzAZ9B9i8PeHPttmRn6onzR+wukt29Z0ETtVcyKKb9JQeO5
4ipDn79/o1IPYLzFyyiP5/oKUP/4zmX/6pbiO6bdzi2kdrhBtRE6ztlUGTI0WBHPOO+nZcIlF5S4
jckQo17l4fcqBJC8p6S7fb4eyfp+IU8PFj6wDQ==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2026.1-2030.x", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
GUQu/hEzrCx6whrKX9cnRKGYwu/EkGwKC+5ZIAahvY/upngQfvNVWyz4hLS5Q+jQdoupTTPWruY8
5QnccTfRLO/UNkPmbg8atB4asCjrKgLIhzPG1pqhoH9BtKKby74jLu4vyRH0Hk9XOXkAXLos7eBX
Nudw/vzxy74RzWXjstE5NRhMqfXi+jrP7VLV+NT9AN7PZQ8SsVifNwD2P2HwGzqQT/beYW8LvNbr
bRbtDAwcCcJomfkUvNb4pYE7MuJK22aox2ar8nUAviLnxnmy/ASVSGou0mCxgkZKW88UP70HDIhl
aueFj0IyK2H6IPJM9GCgGAwEeA0w0rzI7faPlg==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
YHSFaIRKyhIVU+ZO/EyZESP/nTM928AcWJGbKx6Nxkm8PEl7yBr3z8S8G0MbToKUpAO14Ei843y2
QSES26grec+g5bQHTjG1w5mR0gi3IRbGAT8ctIbI6qe8HxLmMViuDiYNb2JRHPBhpGjx1o9s0K53
1FVtSLcIMPdvZ6vGzYYlswxXiOA7D0qdnIFeJXb/6BzeYM/ZSO3kXFNYZVuhaNU0AcFxQzxAe/sK
lx5QdNGpyfexd+UnTCdHIul+eFr91+gTUaOVHDR7qvAiX+c3k+nbn4d1gBOExbPG5xXxO9QzpWZH
pkGcv5/2mmPVGGa6bx1rd+/wxxqJYs2r4GBQhQ==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
SuOFRD2tIt83R5vOz6fwY9Uj1WJom9jlw00FrgpAa9zzHh8NDaN1pvHliEpw0RI/EXGai+RqFTtv
ODI2Qchq2R+Ohalo8v9B//WzHrQEoZOqY8ExEpKNbhp2IJiwsZKz4enjUze+QgFiZFFBQSuEtvRx
6PvI0tTjXp4d4nJZP6HbKHFzj2SEggoTEvkYm2QqrEIRu3HQ9cXOaM9B77eWbQvHHj8yGYRw4A5u
Grwq5j0VzH8/eaysSLlB32jy65hpz1XiigFMnu01jNTA/Fh2qkMYpJeiiityiftiHDGBeEi78AUU
DCNlSbHo0NgXbyxwgV82OqxM0bTJUXK6Gh6/8xgla6TEAub1vTzQH5Uche+S6QnV24o6ll5HwYyV
RoBr27Aj0mceN3MNqSTnsoEMthFh1MLmp0imxgG/6NjNFKABJTDuaGPLE9XjU59knvKP1VKk9Fp5
rI7Y3IvGFhu0bHKEhV60LLTosXWr9gzS3uKCMCb0T38cAx5GX6FcChb0

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
WC3gV9hDsJlJGDWXD9/OXXBzEn6vsr7+oOdKz7gm4Rk/FFR50y93jhYmcWd1K2InGg42AOhIHo2Z
TvhSjky9Smc6kaftDv0qbAD/y3awUgVWMhvanfJnlEuAZfoFEJGwGr9jYg55AvfvuX1rQTtKoUFi
ACZ7pJVaLnkCKFVPNuhRAQxCs7KLW7cG1ALcdtOdnRrcG3bh4dHzct2JzL2/VK03C8gPKr3uM6DE
9O0lltoTf/AzP3jfV2LZekZChJx+UY4WWMhnVCiQKoa9voReSAKbrxHl/hqJvWQiYa6CFpABdUpX
fjEHVkVIdpnVpslTz0sOxXMvpxX7F8T6O5KvOA==

`pragma protect key_keyowner="Synplicity", key_keyname="SYNP15_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Iqc6J3NDm5J0Ukvjev1H/S4Q4RmJahnBq0A8nClyXeu33t4xanh+aGq3+WcR0KQRtSZvQDrbXWvy
VpRaHzQu/lgwraB5780gv5qhqt1D3uYyerl5fx6fl2ozWlr8yZKs/qaDlktEWGF0MPUsJuYE6ZcM
72yOpO5/ynMUgwJs9FVcK5pRasgkXgOUeN1tA6mmLAiYCor4CtxoB2CGVa0z1Xsrai6cNrXCDd8I
D1f10kYi4ICIsU7uhC3hLMQ66OSpgzGDdHUq52hVB7ESc7B/fk4nrcm0mSK0cPc0un7O8vvvykdb
kA7qDovHJqWd0VWle0m3J0DvA2pKJUU4AmG51A==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-PREC-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Y+N5GKAwdOuN9nS/lU52Y4ZNhFpP5Eg6jiLvP1rQk7jt7v332HLd3dDgIcKOvTZ+cT2qc/fEH3km
qRW6R6MDwiTEv5NDgR96180FbWhHKmyQ/AZmvgAhcSnKARj27eDEkTFcUfN+RgRNycooCPjQ2LvE
RAHSYS+ob7G8GxymUfgoG2pJ1BZF8n98Yv+Aj+fx3pPWyFx63XYQu0VIla5KV1WkhDxakW9v4pJh
kWzHMGwdhrs9q2KAQjFgZaDXVv5oFd/wcJWXkvkbsRdm3Ok9s3OwuaW9LsKnBGReVg6ii5BR+7Za
9w0kFZHcWjmf5ns8L/rFEzHcIGqE15ZlLKYekg==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 59760)
`pragma protect data_block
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
xPTuNrQisZ5fSelfvnE0j9Rj1hU2YGzY
`pragma protect end_protected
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
