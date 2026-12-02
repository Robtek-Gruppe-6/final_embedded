-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
-- Date        : Tue Dec  1 23:14:27 2026
-- Host        : ChristofferBJ running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim
--               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_bram_writer_0_0/system_bram_writer_0_0_sim_netlist.vhdl
-- Design      : system_bram_writer_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xc7z020clg400-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_bram_writer_0_0_bram_writer is
  port (
    bram_addr : out STD_LOGIC_VECTOR ( 29 downto 0 );
    bram_din : out STD_LOGIC_VECTOR ( 7 downto 0 );
    bram_we : out STD_LOGIC_VECTOR ( 0 to 0 );
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    imu_data : in STD_LOGIC_VECTOR ( 7 downto 0 );
    data_valid : in STD_LOGIC;
    rec_active : in STD_LOGIC
  );
  attribute ORIG_REF_NAME : string;
  attribute ORIG_REF_NAME of system_bram_writer_0_0_bram_writer : entity is "bram_writer";
end system_bram_writer_0_0_bram_writer;

architecture STRUCTURE of system_bram_writer_0_0_bram_writer is
  signal addr_cnt : STD_LOGIC_VECTOR ( 31 downto 0 );
  signal addr_cnt00_out : STD_LOGIC;
  signal \addr_cnt[0]_i_1_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_10_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_11_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_12_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_1_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_5_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_6_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_7_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_8_n_0\ : STD_LOGIC;
  signal \addr_cnt[31]_i_9_n_0\ : STD_LOGIC;
  signal addr_cnt_0 : STD_LOGIC_VECTOR ( 31 downto 1 );
  signal \addr_cnt_reg[12]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[12]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[12]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[12]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[16]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[16]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[16]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[16]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[20]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[20]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[20]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[20]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[24]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[24]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[24]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[24]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[28]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[28]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[28]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[28]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[31]_i_4_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[31]_i_4_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[4]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[4]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[4]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[4]_i_2_n_3\ : STD_LOGIC;
  signal \addr_cnt_reg[8]_i_2_n_0\ : STD_LOGIC;
  signal \addr_cnt_reg[8]_i_2_n_1\ : STD_LOGIC;
  signal \addr_cnt_reg[8]_i_2_n_2\ : STD_LOGIC;
  signal \addr_cnt_reg[8]_i_2_n_3\ : STD_LOGIC;
  signal addr_reg : STD_LOGIC_VECTOR ( 0 to 0 );
  signal data0 : STD_LOGIC_VECTOR ( 31 downto 1 );
  signal rec_prev : STD_LOGIC;
  signal rec_prev_i_1_n_0 : STD_LOGIC;
  signal we_reg_i_1_n_0 : STD_LOGIC;
  signal \NLW_addr_cnt_reg[31]_i_4_CO_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 downto 2 );
  signal \NLW_addr_cnt_reg[31]_i_4_O_UNCONNECTED\ : STD_LOGIC_VECTOR ( 3 to 3 );
  attribute ADDER_THRESHOLD : integer;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[12]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[16]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[20]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[24]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[28]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[31]_i_4\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[4]_i_2\ : label is 35;
  attribute ADDER_THRESHOLD of \addr_cnt_reg[8]_i_2\ : label is 35;
  attribute SOFT_HLUTNM : string;
  attribute SOFT_HLUTNM of rec_prev_i_1 : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of we_reg_i_1 : label is "soft_lutpair0";
begin
\addr_cnt[0]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"0000FFFE"
    )
        port map (
      I0 => \addr_cnt[31]_i_5_n_0\,
      I1 => \addr_cnt[31]_i_6_n_0\,
      I2 => \addr_cnt[31]_i_7_n_0\,
      I3 => \addr_cnt[31]_i_8_n_0\,
      I4 => addr_cnt(0),
      O => \addr_cnt[0]_i_1_n_0\
    );
\addr_cnt[10]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(10),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(10)
    );
\addr_cnt[11]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(11),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(11)
    );
\addr_cnt[12]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(12),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(12)
    );
\addr_cnt[13]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(13),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(13)
    );
\addr_cnt[14]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(14),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(14)
    );
\addr_cnt[15]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(15),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(15)
    );
\addr_cnt[16]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(16),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(16)
    );
\addr_cnt[17]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(17),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(17)
    );
\addr_cnt[18]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(18),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(18)
    );
\addr_cnt[19]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(19),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(19)
    );
\addr_cnt[1]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(1),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(1)
    );
\addr_cnt[20]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(20),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(20)
    );
\addr_cnt[21]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(21),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(21)
    );
\addr_cnt[22]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(22),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(22)
    );
\addr_cnt[23]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(23),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(23)
    );
\addr_cnt[24]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(24),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(24)
    );
\addr_cnt[25]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(25),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(25)
    );
\addr_cnt[26]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(26),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(26)
    );
\addr_cnt[27]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(27),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(27)
    );
\addr_cnt[28]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(28),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(28)
    );
\addr_cnt[29]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(29),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(29)
    );
\addr_cnt[2]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(2),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(2)
    );
\addr_cnt[30]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(30),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(30)
    );
\addr_cnt[31]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"BA"
    )
        port map (
      I0 => rst,
      I1 => rec_prev,
      I2 => rec_active,
      O => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt[31]_i_10\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"FFFE"
    )
        port map (
      I0 => addr_cnt(2),
      I1 => addr_cnt(28),
      I2 => addr_cnt(31),
      I3 => addr_cnt(29),
      O => \addr_cnt[31]_i_10_n_0\
    );
\addr_cnt[31]_i_11\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"7FFF"
    )
        port map (
      I0 => addr_cnt(5),
      I1 => addr_cnt(4),
      I2 => addr_cnt(7),
      I3 => addr_cnt(6),
      O => \addr_cnt[31]_i_11_n_0\
    );
\addr_cnt[31]_i_12\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"FFFE"
    )
        port map (
      I0 => addr_cnt(18),
      I1 => addr_cnt(19),
      I2 => addr_cnt(16),
      I3 => addr_cnt(17),
      O => \addr_cnt[31]_i_12_n_0\
    );
\addr_cnt[31]_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => data_valid,
      I1 => rec_active,
      O => addr_cnt00_out
    );
\addr_cnt[31]_i_3\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(31),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(31)
    );
\addr_cnt[31]_i_5\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFFFFFE"
    )
        port map (
      I0 => addr_cnt(13),
      I1 => addr_cnt(12),
      I2 => addr_cnt(15),
      I3 => addr_cnt(14),
      I4 => \addr_cnt[31]_i_9_n_0\,
      O => \addr_cnt[31]_i_5_n_0\
    );
\addr_cnt[31]_i_6\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFFFFFE"
    )
        port map (
      I0 => addr_cnt(26),
      I1 => addr_cnt(27),
      I2 => addr_cnt(24),
      I3 => addr_cnt(25),
      I4 => \addr_cnt[31]_i_10_n_0\,
      O => \addr_cnt[31]_i_6_n_0\
    );
\addr_cnt[31]_i_7\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFF7FFF"
    )
        port map (
      I0 => addr_cnt(1),
      I1 => addr_cnt(3),
      I2 => addr_cnt(9),
      I3 => addr_cnt(0),
      I4 => \addr_cnt[31]_i_11_n_0\,
      O => \addr_cnt[31]_i_7_n_0\
    );
\addr_cnt[31]_i_8\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFFFEFF"
    )
        port map (
      I0 => addr_cnt(21),
      I1 => addr_cnt(20),
      I2 => addr_cnt(30),
      I3 => addr_cnt(8),
      I4 => \addr_cnt[31]_i_12_n_0\,
      O => \addr_cnt[31]_i_8_n_0\
    );
\addr_cnt[31]_i_9\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"FFFE"
    )
        port map (
      I0 => addr_cnt(10),
      I1 => addr_cnt(11),
      I2 => addr_cnt(23),
      I3 => addr_cnt(22),
      O => \addr_cnt[31]_i_9_n_0\
    );
\addr_cnt[3]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(3),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(3)
    );
\addr_cnt[4]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(4),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(4)
    );
\addr_cnt[5]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(5),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(5)
    );
\addr_cnt[6]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(6),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(6)
    );
\addr_cnt[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(7),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(7)
    );
\addr_cnt[8]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(8),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(8)
    );
\addr_cnt[9]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"AAAAAAA8"
    )
        port map (
      I0 => data0(9),
      I1 => \addr_cnt[31]_i_5_n_0\,
      I2 => \addr_cnt[31]_i_6_n_0\,
      I3 => \addr_cnt[31]_i_7_n_0\,
      I4 => \addr_cnt[31]_i_8_n_0\,
      O => addr_cnt_0(9)
    );
\addr_cnt_reg[0]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => \addr_cnt[0]_i_1_n_0\,
      Q => addr_cnt(0),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[10]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(10),
      Q => addr_cnt(10),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[11]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(11),
      Q => addr_cnt(11),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[12]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(12),
      Q => addr_cnt(12),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[12]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[8]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[12]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[12]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[12]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[12]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(12 downto 9),
      S(3 downto 0) => addr_cnt(12 downto 9)
    );
\addr_cnt_reg[13]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(13),
      Q => addr_cnt(13),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[14]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(14),
      Q => addr_cnt(14),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[15]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(15),
      Q => addr_cnt(15),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[16]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(16),
      Q => addr_cnt(16),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[16]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[12]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[16]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[16]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[16]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[16]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(16 downto 13),
      S(3 downto 0) => addr_cnt(16 downto 13)
    );
\addr_cnt_reg[17]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(17),
      Q => addr_cnt(17),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[18]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(18),
      Q => addr_cnt(18),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[19]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(19),
      Q => addr_cnt(19),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[1]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(1),
      Q => addr_cnt(1),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[20]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(20),
      Q => addr_cnt(20),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[20]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[16]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[20]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[20]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[20]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[20]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(20 downto 17),
      S(3 downto 0) => addr_cnt(20 downto 17)
    );
\addr_cnt_reg[21]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(21),
      Q => addr_cnt(21),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[22]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(22),
      Q => addr_cnt(22),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[23]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(23),
      Q => addr_cnt(23),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[24]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(24),
      Q => addr_cnt(24),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[24]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[20]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[24]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[24]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[24]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[24]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(24 downto 21),
      S(3 downto 0) => addr_cnt(24 downto 21)
    );
\addr_cnt_reg[25]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(25),
      Q => addr_cnt(25),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[26]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(26),
      Q => addr_cnt(26),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[27]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(27),
      Q => addr_cnt(27),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[28]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(28),
      Q => addr_cnt(28),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[28]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[24]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[28]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[28]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[28]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[28]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(28 downto 25),
      S(3 downto 0) => addr_cnt(28 downto 25)
    );
\addr_cnt_reg[29]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(29),
      Q => addr_cnt(29),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[2]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(2),
      Q => addr_cnt(2),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[30]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(30),
      Q => addr_cnt(30),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[31]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(31),
      Q => addr_cnt(31),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[31]_i_4\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[28]_i_2_n_0\,
      CO(3 downto 2) => \NLW_addr_cnt_reg[31]_i_4_CO_UNCONNECTED\(3 downto 2),
      CO(1) => \addr_cnt_reg[31]_i_4_n_2\,
      CO(0) => \addr_cnt_reg[31]_i_4_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3) => \NLW_addr_cnt_reg[31]_i_4_O_UNCONNECTED\(3),
      O(2 downto 0) => data0(31 downto 29),
      S(3) => '0',
      S(2 downto 0) => addr_cnt(31 downto 29)
    );
\addr_cnt_reg[3]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(3),
      Q => addr_cnt(3),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[4]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(4),
      Q => addr_cnt(4),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[4]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => '0',
      CO(3) => \addr_cnt_reg[4]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[4]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[4]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[4]_i_2_n_3\,
      CYINIT => addr_cnt(0),
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(4 downto 1),
      S(3 downto 0) => addr_cnt(4 downto 1)
    );
\addr_cnt_reg[5]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(5),
      Q => addr_cnt(5),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[6]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(6),
      Q => addr_cnt(6),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[7]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(7),
      Q => addr_cnt(7),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[8]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(8),
      Q => addr_cnt(8),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_cnt_reg[8]_i_2\: unisim.vcomponents.CARRY4
     port map (
      CI => \addr_cnt_reg[4]_i_2_n_0\,
      CO(3) => \addr_cnt_reg[8]_i_2_n_0\,
      CO(2) => \addr_cnt_reg[8]_i_2_n_1\,
      CO(1) => \addr_cnt_reg[8]_i_2_n_2\,
      CO(0) => \addr_cnt_reg[8]_i_2_n_3\,
      CYINIT => '0',
      DI(3 downto 0) => B"0000",
      O(3 downto 0) => data0(8 downto 5),
      S(3 downto 0) => addr_cnt(8 downto 5)
    );
\addr_cnt_reg[9]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_cnt00_out,
      D => addr_cnt_0(9),
      Q => addr_cnt(9),
      R => \addr_cnt[31]_i_1_n_0\
    );
\addr_reg[29]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"80"
    )
        port map (
      I0 => data_valid,
      I1 => rec_prev,
      I2 => rec_active,
      O => addr_reg(0)
    );
\addr_reg_reg[0]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(0),
      Q => bram_addr(0),
      R => rst
    );
\addr_reg_reg[10]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(10),
      Q => bram_addr(10),
      R => rst
    );
\addr_reg_reg[11]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(11),
      Q => bram_addr(11),
      R => rst
    );
\addr_reg_reg[12]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(12),
      Q => bram_addr(12),
      R => rst
    );
\addr_reg_reg[13]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(13),
      Q => bram_addr(13),
      R => rst
    );
\addr_reg_reg[14]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(14),
      Q => bram_addr(14),
      R => rst
    );
\addr_reg_reg[15]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(15),
      Q => bram_addr(15),
      R => rst
    );
\addr_reg_reg[16]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(16),
      Q => bram_addr(16),
      R => rst
    );
\addr_reg_reg[17]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(17),
      Q => bram_addr(17),
      R => rst
    );
\addr_reg_reg[18]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(18),
      Q => bram_addr(18),
      R => rst
    );
\addr_reg_reg[19]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(19),
      Q => bram_addr(19),
      R => rst
    );
\addr_reg_reg[1]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(1),
      Q => bram_addr(1),
      R => rst
    );
\addr_reg_reg[20]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(20),
      Q => bram_addr(20),
      R => rst
    );
\addr_reg_reg[21]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(21),
      Q => bram_addr(21),
      R => rst
    );
\addr_reg_reg[22]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(22),
      Q => bram_addr(22),
      R => rst
    );
\addr_reg_reg[23]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(23),
      Q => bram_addr(23),
      R => rst
    );
\addr_reg_reg[24]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(24),
      Q => bram_addr(24),
      R => rst
    );
\addr_reg_reg[25]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(25),
      Q => bram_addr(25),
      R => rst
    );
\addr_reg_reg[26]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(26),
      Q => bram_addr(26),
      R => rst
    );
\addr_reg_reg[27]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(27),
      Q => bram_addr(27),
      R => rst
    );
\addr_reg_reg[28]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(28),
      Q => bram_addr(28),
      R => rst
    );
\addr_reg_reg[29]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(29),
      Q => bram_addr(29),
      R => rst
    );
\addr_reg_reg[2]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(2),
      Q => bram_addr(2),
      R => rst
    );
\addr_reg_reg[3]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(3),
      Q => bram_addr(3),
      R => rst
    );
\addr_reg_reg[4]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(4),
      Q => bram_addr(4),
      R => rst
    );
\addr_reg_reg[5]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(5),
      Q => bram_addr(5),
      R => rst
    );
\addr_reg_reg[6]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(6),
      Q => bram_addr(6),
      R => rst
    );
\addr_reg_reg[7]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(7),
      Q => bram_addr(7),
      R => rst
    );
\addr_reg_reg[8]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(8),
      Q => bram_addr(8),
      R => rst
    );
\addr_reg_reg[9]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => addr_cnt(9),
      Q => bram_addr(9),
      R => rst
    );
\data_reg_reg[0]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(0),
      Q => bram_din(0),
      R => rst
    );
\data_reg_reg[1]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(1),
      Q => bram_din(1),
      R => rst
    );
\data_reg_reg[2]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(2),
      Q => bram_din(2),
      R => rst
    );
\data_reg_reg[3]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(3),
      Q => bram_din(3),
      R => rst
    );
\data_reg_reg[4]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(4),
      Q => bram_din(4),
      R => rst
    );
\data_reg_reg[5]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(5),
      Q => bram_din(5),
      R => rst
    );
\data_reg_reg[6]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(6),
      Q => bram_din(6),
      R => rst
    );
\data_reg_reg[7]\: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      D => imu_data(7),
      Q => bram_din(7),
      R => rst
    );
rec_prev_i_1: unisim.vcomponents.LUT2
    generic map(
      INIT => X"2"
    )
        port map (
      I0 => rec_active,
      I1 => rst,
      O => rec_prev_i_1_n_0
    );
rec_prev_reg: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      D => rec_prev_i_1_n_0,
      Q => rec_prev,
      R => '0'
    );
we_reg_i_1: unisim.vcomponents.LUT4
    generic map(
      INIT => X"0080"
    )
        port map (
      I0 => data_valid,
      I1 => rec_active,
      I2 => rec_prev,
      I3 => rst,
      O => we_reg_i_1_n_0
    );
we_reg_reg: unisim.vcomponents.FDRE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      D => we_reg_i_1_n_0,
      Q => bram_we(0),
      R => '0'
    );
end STRUCTURE;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_bram_writer_0_0 is
  port (
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    rec_active : in STD_LOGIC;
    imu_data : in STD_LOGIC_VECTOR ( 7 downto 0 );
    data_valid : in STD_LOGIC;
    bram_clk : out STD_LOGIC;
    bram_en : out STD_LOGIC;
    bram_we : out STD_LOGIC_VECTOR ( 3 downto 0 );
    bram_addr : out STD_LOGIC_VECTOR ( 31 downto 0 );
    bram_din : out STD_LOGIC_VECTOR ( 31 downto 0 )
  );
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of system_bram_writer_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of system_bram_writer_0_0 : entity is "system_bram_writer_0_0,bram_writer,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of system_bram_writer_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of system_bram_writer_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of system_bram_writer_0_0 : entity is "bram_writer,Vivado 2026.1";
end system_bram_writer_0_0;

architecture STRUCTURE of system_bram_writer_0_0 is
  signal \<const0>\ : STD_LOGIC;
  signal \<const1>\ : STD_LOGIC;
  signal \^bram_addr\ : STD_LOGIC_VECTOR ( 31 downto 2 );
  signal \^bram_din\ : STD_LOGIC_VECTOR ( 7 downto 0 );
  signal \^bram_we\ : STD_LOGIC_VECTOR ( 0 to 0 );
  signal \^clk\ : STD_LOGIC;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of bram_clk : signal is "xilinx.com:signal:clock:1.0 bram_clk CLK";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of bram_clk : signal is "master";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of bram_clk : signal is "XIL_INTERFACENAME bram_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, CLK_DOMAIN system_bram_writer_0_0_bram_clk, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 clk CLK";
  attribute X_INTERFACE_MODE of clk : signal is "slave";
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of rst : signal is "xilinx.com:signal:reset:1.0 rst RST";
  attribute X_INTERFACE_MODE of rst : signal is "slave";
  attribute X_INTERFACE_PARAMETER of rst : signal is "XIL_INTERFACENAME rst, POLARITY ACTIVE_LOW, INSERT_VIP 0";
begin
  \^clk\ <= clk;
  bram_addr(31 downto 2) <= \^bram_addr\(31 downto 2);
  bram_addr(1) <= \<const0>\;
  bram_addr(0) <= \<const0>\;
  bram_clk <= \^clk\;
  bram_din(31) <= \<const0>\;
  bram_din(30) <= \<const0>\;
  bram_din(29) <= \<const0>\;
  bram_din(28) <= \<const0>\;
  bram_din(27) <= \<const0>\;
  bram_din(26) <= \<const0>\;
  bram_din(25) <= \<const0>\;
  bram_din(24) <= \<const0>\;
  bram_din(23) <= \<const0>\;
  bram_din(22) <= \<const0>\;
  bram_din(21) <= \<const0>\;
  bram_din(20) <= \<const0>\;
  bram_din(19) <= \<const0>\;
  bram_din(18) <= \<const0>\;
  bram_din(17) <= \<const0>\;
  bram_din(16) <= \<const0>\;
  bram_din(15) <= \<const0>\;
  bram_din(14) <= \<const0>\;
  bram_din(13) <= \<const0>\;
  bram_din(12) <= \<const0>\;
  bram_din(11) <= \<const0>\;
  bram_din(10) <= \<const0>\;
  bram_din(9) <= \<const0>\;
  bram_din(8) <= \<const0>\;
  bram_din(7 downto 0) <= \^bram_din\(7 downto 0);
  bram_en <= \<const1>\;
  bram_we(3) <= \^bram_we\(0);
  bram_we(2) <= \^bram_we\(0);
  bram_we(1) <= \^bram_we\(0);
  bram_we(0) <= \^bram_we\(0);
GND: unisim.vcomponents.GND
     port map (
      G => \<const0>\
    );
VCC: unisim.vcomponents.VCC
     port map (
      P => \<const1>\
    );
inst: entity work.system_bram_writer_0_0_bram_writer
     port map (
      bram_addr(29 downto 0) => \^bram_addr\(31 downto 2),
      bram_din(7 downto 0) => \^bram_din\(7 downto 0),
      bram_we(0) => \^bram_we\(0),
      clk => \^clk\,
      data_valid => data_valid,
      imu_data(7 downto 0) => imu_data(7 downto 0),
      rec_active => rec_active,
      rst => rst
    );
end STRUCTURE;
