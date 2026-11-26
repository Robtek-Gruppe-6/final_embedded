// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
// Date        : Thu Nov 26 11:31:30 2026
// Host        : ChristofferBJ running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_axi_bram_ctrl_0_bram_0/system_axi_bram_ctrl_0_bram_0_sim_netlist.v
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
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 60048)
`pragma protect data_block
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
HLjJ1jQ6zgvPD3J5O8+VV2ytGxMGMfrikJyk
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
