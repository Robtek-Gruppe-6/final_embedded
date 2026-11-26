-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
-- Date        : Thu Nov 26 11:31:07 2026
-- Host        : ChristofferBJ running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim
--               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_CTRL_0_0/system_CTRL_0_0_sim_netlist.vhdl
-- Design      : system_CTRL_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xc7z020clg400-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_CTRL_0_0_CTRL is
  port (
    data1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    data_ready : out STD_LOGIC;
    cs : out STD_LOGIC;
    SCLK : out STD_LOGIC;
    MOSI : out STD_LOGIC;
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    en : in STD_LOGIC;
    addr1 : in STD_LOGIC_VECTOR ( 6 downto 0 );
    MISO : in STD_LOGIC
  );
  attribute ORIG_REF_NAME : string;
  attribute ORIG_REF_NAME of system_CTRL_0_0_CTRL : entity is "CTRL";
end system_CTRL_0_0_CTRL;

architecture STRUCTURE of system_CTRL_0_0_CTRL is
  signal \FSM_onehot_current_state[0]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[0]_i_2_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[1]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[2]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[3]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[4]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[5]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[6]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[7]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state[8]_i_1_n_0\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[0]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[1]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[2]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[3]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[4]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[5]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[6]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[7]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[8]\ : STD_LOGIC;
  signal \FSM_onehot_current_state_reg_n_0_[9]\ : STD_LOGIC;
  signal MOSI_reg_i_1_n_0 : STD_LOGIC;
  signal MOSI_reg_i_2_n_0 : STD_LOGIC;
  signal SCLK_reg_i_1_n_0 : STD_LOGIC;
  signal SCLK_reg_i_2_n_0 : STD_LOGIC;
  signal SCLK_reg_i_3_n_0 : STD_LOGIC;
  signal SCLK_reg_i_4_n_0 : STD_LOGIC;
  signal addr_reg : STD_LOGIC_VECTOR ( 0 to 0 );
  signal \addr_reg[0]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[1]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[2]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[3]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[4]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[5]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[6]_i_1_n_0\ : STD_LOGIC;
  signal \addr_reg[7]_i_2_n_0\ : STD_LOGIC;
  signal addr_reg_conf : STD_LOGIC_VECTOR ( 0 to 0 );
  signal addr_reg_conf0_in : STD_LOGIC_VECTOR ( 15 downto 7 );
  signal cfg_step_i_1_n_0 : STD_LOGIC;
  signal conf_flag : STD_LOGIC;
  signal conf_flag_i_1_n_0 : STD_LOGIC;
  signal \count[0]_i_1_n_0\ : STD_LOGIC;
  signal \count[1]_i_1_n_0\ : STD_LOGIC;
  signal \count[2]_i_1_n_0\ : STD_LOGIC;
  signal count_conf : STD_LOGIC_VECTOR ( 0 to 0 );
  signal \count_conf[0]_i_1_n_0\ : STD_LOGIC;
  signal \count_conf[1]_i_1_n_0\ : STD_LOGIC;
  signal \count_conf[2]_i_1_n_0\ : STD_LOGIC;
  signal \count_conf[3]_i_2_n_0\ : STD_LOGIC;
  signal \count_conf_reg_n_0_[0]\ : STD_LOGIC;
  signal \count_conf_reg_n_0_[1]\ : STD_LOGIC;
  signal \count_conf_reg_n_0_[2]\ : STD_LOGIC;
  signal \count_conf_reg_n_0_[3]\ : STD_LOGIC;
  signal \count_reg_n_0_[0]\ : STD_LOGIC;
  signal \count_reg_n_0_[1]\ : STD_LOGIC;
  signal \count_reg_n_0_[2]\ : STD_LOGIC;
  signal cs_reg_i_1_n_0 : STD_LOGIC;
  signal cs_reg_i_2_n_0 : STD_LOGIC;
  signal \data1_reg[0]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[1]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[2]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[3]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[4]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[5]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[6]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[7]_i_1_n_0\ : STD_LOGIC;
  signal \data1_reg[7]_i_2_n_0\ : STD_LOGIC;
  signal data_reg : STD_LOGIC_VECTOR ( 0 to 0 );
  signal \data_reg[0]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[1]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[2]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[3]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[4]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[5]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[6]_i_1_n_0\ : STD_LOGIC;
  signal \data_reg[7]_i_2_n_0\ : STD_LOGIC;
  signal \data_reg_reg_n_0_[7]\ : STD_LOGIC;
  signal in12 : STD_LOGIC_VECTOR ( 7 downto 1 );
  signal in13 : STD_LOGIC_VECTOR ( 8 to 8 );
  signal in14 : STD_LOGIC_VECTOR ( 15 downto 7 );
  signal in16 : STD_LOGIC_VECTOR ( 7 downto 1 );
  signal p_0_in : STD_LOGIC;
  signal p_1_in : STD_LOGIC;
  attribute SOFT_HLUTNM : string;
  attribute SOFT_HLUTNM of \FSM_onehot_current_state[1]_i_1\ : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \FSM_onehot_current_state[7]_i_1\ : label is "soft_lutpair1";
  attribute SOFT_HLUTNM of \FSM_onehot_current_state[8]_i_1\ : label is "soft_lutpair1";
  attribute FSM_ENCODED_STATES : string;
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[0]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[1]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[2]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[3]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[4]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[5]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[6]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[7]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[8]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute FSM_ENCODED_STATES of \FSM_onehot_current_state_reg[9]\ : label is "s3:0001000000,s4:0010000000,s2:0000100000,s1:0000010000,s0:0000000001,s_conf_1:0000000010,s_conf_3:0000001000,s6:1000000000,s_conf_2:0000000100,s5:0100000000";
  attribute XILINX_LEGACY_PRIM : string;
  attribute XILINX_LEGACY_PRIM of MOSI_reg : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP : string;
  attribute XILINX_TRANSFORM_PINMAP of MOSI_reg : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of MOSI_reg_i_1 : label is "soft_lutpair2";
  attribute SOFT_HLUTNM of MOSI_reg_i_2 : label is "soft_lutpair2";
  attribute XILINX_LEGACY_PRIM of SCLK_reg : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of SCLK_reg : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of SCLK_reg_i_3 : label is "soft_lutpair11";
  attribute SOFT_HLUTNM of SCLK_reg_i_4 : label is "soft_lutpair9";
  attribute SOFT_HLUTNM of \addr_reg[0]_i_1\ : label is "soft_lutpair10";
  attribute SOFT_HLUTNM of \addr_reg[7]_i_2\ : label is "soft_lutpair10";
  attribute SOFT_HLUTNM of \addr_reg_conf[10]_i_1\ : label is "soft_lutpair14";
  attribute SOFT_HLUTNM of \addr_reg_conf[11]_i_1\ : label is "soft_lutpair13";
  attribute SOFT_HLUTNM of \addr_reg_conf[12]_i_1\ : label is "soft_lutpair3";
  attribute SOFT_HLUTNM of \addr_reg_conf[13]_i_1\ : label is "soft_lutpair13";
  attribute SOFT_HLUTNM of \addr_reg_conf[14]_i_1\ : label is "soft_lutpair12";
  attribute SOFT_HLUTNM of \addr_reg_conf[15]_i_2\ : label is "soft_lutpair12";
  attribute SOFT_HLUTNM of \addr_reg_conf[8]_i_1\ : label is "soft_lutpair3";
  attribute SOFT_HLUTNM of \addr_reg_conf[9]_i_1\ : label is "soft_lutpair14";
  attribute SOFT_HLUTNM of conf_flag_i_1 : label is "soft_lutpair4";
  attribute SOFT_HLUTNM of \count[0]_i_1\ : label is "soft_lutpair0";
  attribute XILINX_LEGACY_PRIM of cs_reg : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of cs_reg : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of cs_reg_i_2 : label is "soft_lutpair0";
  attribute XILINX_LEGACY_PRIM of \data1_reg[0]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[0]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[0]_i_1\ : label is "soft_lutpair5";
  attribute XILINX_LEGACY_PRIM of \data1_reg[1]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[1]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[1]_i_1\ : label is "soft_lutpair5";
  attribute XILINX_LEGACY_PRIM of \data1_reg[2]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[2]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[2]_i_1\ : label is "soft_lutpair6";
  attribute XILINX_LEGACY_PRIM of \data1_reg[3]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[3]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[3]_i_1\ : label is "soft_lutpair6";
  attribute XILINX_LEGACY_PRIM of \data1_reg[4]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[4]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[4]_i_1\ : label is "soft_lutpair7";
  attribute XILINX_LEGACY_PRIM of \data1_reg[5]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[5]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[5]_i_1\ : label is "soft_lutpair7";
  attribute XILINX_LEGACY_PRIM of \data1_reg[6]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[6]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[6]_i_1\ : label is "soft_lutpair8";
  attribute XILINX_LEGACY_PRIM of \data1_reg[7]\ : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of \data1_reg[7]\ : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data1_reg[7]_i_1\ : label is "soft_lutpair8";
  attribute SOFT_HLUTNM of \data1_reg[7]_i_2\ : label is "soft_lutpair9";
  attribute XILINX_LEGACY_PRIM of data_ready_reg : label is "LD";
  attribute XILINX_TRANSFORM_PINMAP of data_ready_reg : label is "VCC:GE GND:CLR";
  attribute SOFT_HLUTNM of \data_reg[1]_i_1\ : label is "soft_lutpair17";
  attribute SOFT_HLUTNM of \data_reg[2]_i_1\ : label is "soft_lutpair17";
  attribute SOFT_HLUTNM of \data_reg[3]_i_1\ : label is "soft_lutpair16";
  attribute SOFT_HLUTNM of \data_reg[4]_i_1\ : label is "soft_lutpair16";
  attribute SOFT_HLUTNM of \data_reg[5]_i_1\ : label is "soft_lutpair15";
  attribute SOFT_HLUTNM of \data_reg[6]_i_1\ : label is "soft_lutpair15";
  attribute SOFT_HLUTNM of \data_reg[7]_i_2\ : label is "soft_lutpair11";
begin
\FSM_onehot_current_state[0]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"AAEAFFFFAAEAAAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => conf_flag,
      I3 => en,
      I4 => \FSM_onehot_current_state[0]_i_2_n_0\,
      I5 => \FSM_onehot_current_state_reg_n_0_[3]\,
      O => \FSM_onehot_current_state[0]_i_1_n_0\
    );
\FSM_onehot_current_state[0]_i_2\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"FF7F"
    )
        port map (
      I0 => \count_conf_reg_n_0_[3]\,
      I1 => \count_conf_reg_n_0_[1]\,
      I2 => \count_conf_reg_n_0_[2]\,
      I3 => \count_conf_reg_n_0_[0]\,
      O => \FSM_onehot_current_state[0]_i_2_n_0\
    );
\FSM_onehot_current_state[1]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"2"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => conf_flag,
      O => \FSM_onehot_current_state[1]_i_1_n_0\
    );
\FSM_onehot_current_state[2]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FFFFFFFF2AAAAAAA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \count_conf_reg_n_0_[3]\,
      I2 => \count_conf_reg_n_0_[1]\,
      I3 => \count_conf_reg_n_0_[2]\,
      I4 => \count_conf_reg_n_0_[0]\,
      I5 => \FSM_onehot_current_state_reg_n_0_[1]\,
      O => \FSM_onehot_current_state[2]_i_1_n_0\
    );
\FSM_onehot_current_state[3]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"ECCCCCCC0CCCCCCC"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I2 => \count_conf_reg_n_0_[3]\,
      I3 => \count_conf_reg_n_0_[1]\,
      I4 => \count_conf_reg_n_0_[2]\,
      I5 => \count_conf_reg_n_0_[0]\,
      O => \FSM_onehot_current_state[3]_i_1_n_0\
    );
\FSM_onehot_current_state[4]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"80"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => conf_flag,
      I2 => en,
      O => \FSM_onehot_current_state[4]_i_1_n_0\
    );
\FSM_onehot_current_state[5]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFF2AAA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I1 => \count_reg_n_0_[1]\,
      I2 => \count_reg_n_0_[0]\,
      I3 => \count_reg_n_0_[2]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[4]\,
      O => \FSM_onehot_current_state[5]_i_1_n_0\
    );
\FSM_onehot_current_state[6]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"EAAA2AAA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[6]\,
      I1 => \count_reg_n_0_[1]\,
      I2 => \count_reg_n_0_[0]\,
      I3 => \count_reg_n_0_[2]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[5]\,
      O => \FSM_onehot_current_state[6]_i_1_n_0\
    );
\FSM_onehot_current_state[7]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"EAAA2AAA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => \count_reg_n_0_[1]\,
      I2 => \count_reg_n_0_[0]\,
      I3 => \count_reg_n_0_[2]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[6]\,
      O => \FSM_onehot_current_state[7]_i_1_n_0\
    );
\FSM_onehot_current_state[8]_i_1\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"8000"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => \count_reg_n_0_[2]\,
      I2 => \count_reg_n_0_[0]\,
      I3 => \count_reg_n_0_[1]\,
      O => \FSM_onehot_current_state[8]_i_1_n_0\
    );
\FSM_onehot_current_state_reg[0]\: unisim.vcomponents.FDPE
    generic map(
      INIT => '1'
    )
        port map (
      C => clk,
      CE => '1',
      D => \FSM_onehot_current_state[0]_i_1_n_0\,
      PRE => rst,
      Q => \FSM_onehot_current_state_reg_n_0_[0]\
    );
\FSM_onehot_current_state_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[1]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[1]\
    );
\FSM_onehot_current_state_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[2]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[2]\
    );
\FSM_onehot_current_state_reg[3]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[3]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[3]\
    );
\FSM_onehot_current_state_reg[4]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[4]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[4]\
    );
\FSM_onehot_current_state_reg[5]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[5]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[5]\
    );
\FSM_onehot_current_state_reg[6]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[6]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[6]\
    );
\FSM_onehot_current_state_reg[7]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[7]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[7]\
    );
\FSM_onehot_current_state_reg[8]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state[8]_i_1_n_0\,
      Q => \FSM_onehot_current_state_reg_n_0_[8]\
    );
\FSM_onehot_current_state_reg[9]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \FSM_onehot_current_state_reg_n_0_[8]\,
      Q => \FSM_onehot_current_state_reg_n_0_[9]\
    );
MOSI_reg: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => MOSI_reg_i_1_n_0,
      G => MOSI_reg_i_2_n_0,
      GE => '1',
      Q => MOSI
    );
MOSI_reg_i_1: unisim.vcomponents.LUT4
    generic map(
      INIT => X"F888"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => p_0_in,
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => p_1_in,
      O => MOSI_reg_i_1_n_0
    );
MOSI_reg_i_2: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      O => MOSI_reg_i_2_n_0
    );
SCLK_reg: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => SCLK_reg_i_1_n_0,
      G => SCLK_reg_i_2_n_0,
      GE => '1',
      Q => SCLK
    );
SCLK_reg_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FFFCFFFCFFFFFFFE"
    )
        port map (
      I0 => SCLK_reg_i_3_n_0,
      I1 => \FSM_onehot_current_state_reg_n_0_[6]\,
      I2 => SCLK_reg_i_4_n_0,
      I3 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I5 => clk,
      O => SCLK_reg_i_1_n_0
    );
SCLK_reg_i_2: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FFFFFFFFFFFFFFFE"
    )
        port map (
      I0 => cs_reg_i_2_n_0,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I5 => \FSM_onehot_current_state_reg_n_0_[3]\,
      O => SCLK_reg_i_2_n_0
    );
SCLK_reg_i_3: unisim.vcomponents.LUT2
    generic map(
      INIT => X"E"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[7]\,
      O => SCLK_reg_i_3_n_0
    );
SCLK_reg_i_4: unisim.vcomponents.LUT2
    generic map(
      INIT => X"E"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[9]\,
      O => SCLK_reg_i_4_n_0
    );
\addr_reg[0]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"F8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I1 => addr1(0),
      I2 => \FSM_onehot_current_state_reg_n_0_[0]\,
      O => \addr_reg[0]_i_1_n_0\
    );
\addr_reg[1]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(1),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(1),
      O => \addr_reg[1]_i_1_n_0\
    );
\addr_reg[2]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(2),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(2),
      O => \addr_reg[2]_i_1_n_0\
    );
\addr_reg[3]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(3),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(3),
      O => \addr_reg[3]_i_1_n_0\
    );
\addr_reg[4]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(4),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(4),
      O => \addr_reg[4]_i_1_n_0\
    );
\addr_reg[5]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(5),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(5),
      O => \addr_reg[5]_i_1_n_0\
    );
\addr_reg[6]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFEAEAEA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => in16(6),
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I4 => addr1(6),
      O => \addr_reg[6]_i_1_n_0\
    );
\addr_reg[7]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[0]\,
      O => addr_reg(0)
    );
\addr_reg[7]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[4]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => in16(7),
      O => \addr_reg[7]_i_2_n_0\
    );
\addr_reg_conf[10]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(10),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(10)
    );
\addr_reg_conf[11]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(11),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(11)
    );
\addr_reg_conf[12]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"F8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => in14(12),
      I2 => \FSM_onehot_current_state_reg_n_0_[1]\,
      O => addr_reg_conf0_in(12)
    );
\addr_reg_conf[13]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(13),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(13)
    );
\addr_reg_conf[14]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(14),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(14)
    );
\addr_reg_conf[15]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[1]\,
      O => addr_reg_conf(0)
    );
\addr_reg_conf[15]_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(15),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(15)
    );
\addr_reg_conf[7]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(7),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(7)
    );
\addr_reg_conf[8]_i_1\: unisim.vcomponents.LUT4
    generic map(
      INIT => X"F888"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[1]\,
      I1 => in13(8),
      I2 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I3 => in14(8),
      O => addr_reg_conf0_in(8)
    );
\addr_reg_conf[9]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => in14(9),
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      O => addr_reg_conf0_in(9)
    );
\addr_reg_conf_reg[10]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(10),
      Q => in14(11)
    );
\addr_reg_conf_reg[11]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(11),
      Q => in14(12)
    );
\addr_reg_conf_reg[12]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(12),
      Q => in14(13)
    );
\addr_reg_conf_reg[13]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(13),
      Q => in14(14)
    );
\addr_reg_conf_reg[14]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(14),
      Q => in14(15)
    );
\addr_reg_conf_reg[15]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(15),
      Q => p_0_in
    );
\addr_reg_conf_reg[6]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => \FSM_onehot_current_state_reg_n_0_[1]\,
      Q => in14(7)
    );
\addr_reg_conf_reg[7]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(7),
      Q => in14(8)
    );
\addr_reg_conf_reg[8]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(8),
      Q => in14(9)
    );
\addr_reg_conf_reg[9]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg_conf(0),
      CLR => rst,
      D => addr_reg_conf0_in(9),
      Q => in14(10)
    );
\addr_reg_reg[0]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[0]_i_1_n_0\,
      Q => in16(1)
    );
\addr_reg_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[1]_i_1_n_0\,
      Q => in16(2)
    );
\addr_reg_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[2]_i_1_n_0\,
      Q => in16(3)
    );
\addr_reg_reg[3]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[3]_i_1_n_0\,
      Q => in16(4)
    );
\addr_reg_reg[4]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[4]_i_1_n_0\,
      Q => in16(5)
    );
\addr_reg_reg[5]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[5]_i_1_n_0\,
      Q => in16(6)
    );
\addr_reg_reg[6]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[6]_i_1_n_0\,
      Q => in16(7)
    );
\addr_reg_reg[7]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => addr_reg(0),
      CLR => rst,
      D => \addr_reg[7]_i_2_n_0\,
      Q => p_1_in
    );
cfg_step_i_1: unisim.vcomponents.LUT6
    generic map(
      INIT => X"FFFFFFFF00800000"
    )
        port map (
      I0 => \count_conf_reg_n_0_[3]\,
      I1 => \count_conf_reg_n_0_[1]\,
      I2 => \count_conf_reg_n_0_[2]\,
      I3 => \count_conf_reg_n_0_[0]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I5 => in13(8),
      O => cfg_step_i_1_n_0
    );
cfg_step_reg: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => cfg_step_i_1_n_0,
      Q => in13(8)
    );
conf_flag_i_1: unisim.vcomponents.LUT4
    generic map(
      INIT => X"FF40"
    )
        port map (
      I0 => \FSM_onehot_current_state[0]_i_2_n_0\,
      I1 => in13(8),
      I2 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I3 => conf_flag,
      O => conf_flag_i_1_n_0
    );
conf_flag_reg: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => conf_flag_i_1_n_0,
      Q => conf_flag
    );
\count[0]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"0001FEFE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[6]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I4 => \count_reg_n_0_[0]\,
      O => \count[0]_i_1_n_0\
    );
\count[1]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"55545557AAA8AAA8"
    )
        port map (
      I0 => \count_reg_n_0_[0]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[6]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I5 => \count_reg_n_0_[1]\,
      O => \count[1]_i_1_n_0\
    );
\count[2]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"707F8080"
    )
        port map (
      I0 => \count_reg_n_0_[0]\,
      I1 => \count_reg_n_0_[1]\,
      I2 => cs_reg_i_2_n_0,
      I3 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I4 => \count_reg_n_0_[2]\,
      O => \count[2]_i_1_n_0\
    );
\count_conf[0]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"00000000BFFFAAAA"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \count_conf_reg_n_0_[2]\,
      I2 => \count_conf_reg_n_0_[1]\,
      I3 => \count_conf_reg_n_0_[3]\,
      I4 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I5 => \count_conf_reg_n_0_[0]\,
      O => \count_conf[0]_i_1_n_0\
    );
\count_conf[1]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0000FFAABFAA0000"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \count_conf_reg_n_0_[2]\,
      I2 => \count_conf_reg_n_0_[3]\,
      I3 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I4 => \count_conf_reg_n_0_[1]\,
      I5 => \count_conf_reg_n_0_[0]\,
      O => \count_conf[1]_i_1_n_0\
    );
\count_conf[2]_i_1\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"00FABA00FA00FA00"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \count_conf_reg_n_0_[3]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I3 => \count_conf_reg_n_0_[2]\,
      I4 => \count_conf_reg_n_0_[0]\,
      I5 => \count_conf_reg_n_0_[1]\,
      O => \count_conf[2]_i_1_n_0\
    );
\count_conf[3]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[3]\,
      O => count_conf(0)
    );
\count_conf[3]_i_2\: unisim.vcomponents.LUT6
    generic map(
      INIT => X"0EA0E0E0E0E0E0E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[3]\,
      I2 => \count_conf_reg_n_0_[3]\,
      I3 => \count_conf_reg_n_0_[0]\,
      I4 => \count_conf_reg_n_0_[2]\,
      I5 => \count_conf_reg_n_0_[1]\,
      O => \count_conf[3]_i_2_n_0\
    );
\count_conf_reg[0]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => count_conf(0),
      CLR => rst,
      D => \count_conf[0]_i_1_n_0\,
      Q => \count_conf_reg_n_0_[0]\
    );
\count_conf_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => count_conf(0),
      CLR => rst,
      D => \count_conf[1]_i_1_n_0\,
      Q => \count_conf_reg_n_0_[1]\
    );
\count_conf_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => count_conf(0),
      CLR => rst,
      D => \count_conf[2]_i_1_n_0\,
      Q => \count_conf_reg_n_0_[2]\
    );
\count_conf_reg[3]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => count_conf(0),
      CLR => rst,
      D => \count_conf[3]_i_2_n_0\,
      Q => \count_conf_reg_n_0_[3]\
    );
\count_reg[0]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \count[0]_i_1_n_0\,
      Q => \count_reg_n_0_[0]\
    );
\count_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \count[1]_i_1_n_0\,
      Q => \count_reg_n_0_[1]\
    );
\count_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => '1',
      CLR => rst,
      D => \count[2]_i_1_n_0\,
      Q => \count_reg_n_0_[2]\
    );
cs_reg: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \FSM_onehot_current_state_reg_n_0_[0]\,
      G => cs_reg_i_1_n_0,
      GE => '1',
      Q => cs
    );
cs_reg_i_1: unisim.vcomponents.LUT5
    generic map(
      INIT => X"FFFFFFFE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[0]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[2]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[1]\,
      I3 => cs_reg_i_2_n_0,
      I4 => \FSM_onehot_current_state_reg_n_0_[4]\,
      O => cs_reg_i_1_n_0
    );
cs_reg_i_2: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[5]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[6]\,
      O => cs_reg_i_2_n_0
    );
\data1_reg[0]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[0]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(0)
    );
\data1_reg[0]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(1),
      O => \data1_reg[0]_i_1_n_0\
    );
\data1_reg[1]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[1]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(1)
    );
\data1_reg[1]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(2),
      O => \data1_reg[1]_i_1_n_0\
    );
\data1_reg[2]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[2]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(2)
    );
\data1_reg[2]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(3),
      O => \data1_reg[2]_i_1_n_0\
    );
\data1_reg[3]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[3]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(3)
    );
\data1_reg[3]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(4),
      O => \data1_reg[3]_i_1_n_0\
    );
\data1_reg[4]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[4]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(4)
    );
\data1_reg[4]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(5),
      O => \data1_reg[4]_i_1_n_0\
    );
\data1_reg[5]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[5]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(5)
    );
\data1_reg[5]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(6),
      O => \data1_reg[5]_i_1_n_0\
    );
\data1_reg[6]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[6]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(6)
    );
\data1_reg[6]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => in12(7),
      O => \data1_reg[6]_i_1_n_0\
    );
\data1_reg[7]\: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \data1_reg[7]_i_1_n_0\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data1(7)
    );
\data1_reg[7]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"E0"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => \data_reg_reg_n_0_[7]\,
      O => \data1_reg[7]_i_1_n_0\
    );
\data1_reg[7]_i_2\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"FE"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[9]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[8]\,
      I2 => \FSM_onehot_current_state_reg_n_0_[0]\,
      O => \data1_reg[7]_i_2_n_0\
    );
data_ready_reg: unisim.vcomponents.LDCE
    generic map(
      INIT => '0'
    )
        port map (
      CLR => '0',
      D => \FSM_onehot_current_state_reg_n_0_[8]\,
      G => \data1_reg[7]_i_2_n_0\,
      GE => '1',
      Q => data_ready
    );
\data_reg[0]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => MISO,
      O => \data_reg[0]_i_1_n_0\
    );
\data_reg[1]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(1),
      O => \data_reg[1]_i_1_n_0\
    );
\data_reg[2]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(2),
      O => \data_reg[2]_i_1_n_0\
    );
\data_reg[3]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(3),
      O => \data_reg[3]_i_1_n_0\
    );
\data_reg[4]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(4),
      O => \data_reg[4]_i_1_n_0\
    );
\data_reg[5]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(5),
      O => \data_reg[5]_i_1_n_0\
    );
\data_reg[6]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(6),
      O => \data_reg[6]_i_1_n_0\
    );
\data_reg[7]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"E"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => \FSM_onehot_current_state_reg_n_0_[0]\,
      O => data_reg(0)
    );
\data_reg[7]_i_2\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"8"
    )
        port map (
      I0 => \FSM_onehot_current_state_reg_n_0_[7]\,
      I1 => in12(7),
      O => \data_reg[7]_i_2_n_0\
    );
\data_reg_reg[0]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[0]_i_1_n_0\,
      Q => in12(1)
    );
\data_reg_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[1]_i_1_n_0\,
      Q => in12(2)
    );
\data_reg_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[2]_i_1_n_0\,
      Q => in12(3)
    );
\data_reg_reg[3]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[3]_i_1_n_0\,
      Q => in12(4)
    );
\data_reg_reg[4]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[4]_i_1_n_0\,
      Q => in12(5)
    );
\data_reg_reg[5]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[5]_i_1_n_0\,
      Q => in12(6)
    );
\data_reg_reg[6]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[6]_i_1_n_0\,
      Q => in12(7)
    );
\data_reg_reg[7]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => data_reg(0),
      CLR => rst,
      D => \data_reg[7]_i_2_n_0\,
      Q => \data_reg_reg_n_0_[7]\
    );
end STRUCTURE;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_CTRL_0_0 is
  port (
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    en : in STD_LOGIC;
    addr1 : in STD_LOGIC_VECTOR ( 7 downto 0 );
    data1 : out STD_LOGIC_VECTOR ( 7 downto 0 );
    data_ready : out STD_LOGIC;
    cs : out STD_LOGIC;
    SCLK : out STD_LOGIC;
    MOSI : out STD_LOGIC;
    MISO : in STD_LOGIC
  );
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of system_CTRL_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of system_CTRL_0_0 : entity is "system_CTRL_0_0,CTRL,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of system_CTRL_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of system_CTRL_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of system_CTRL_0_0 : entity is "CTRL,Vivado 2026.1";
end system_CTRL_0_0;

architecture STRUCTURE of system_CTRL_0_0 is
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 clk CLK";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of clk : signal is "slave";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME clk, ASSOCIATED_RESET rst, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, PHASE 0.0, INSERT_VIP 0";
  attribute X_INTERFACE_INFO of rst : signal is "xilinx.com:signal:reset:1.0 rst RST";
  attribute X_INTERFACE_MODE of rst : signal is "slave";
  attribute X_INTERFACE_PARAMETER of rst : signal is "XIL_INTERFACENAME rst, POLARITY ACTIVE_LOW, INSERT_VIP 0";
begin
inst: entity work.system_CTRL_0_0_CTRL
     port map (
      MISO => MISO,
      MOSI => MOSI,
      SCLK => SCLK,
      addr1(6 downto 0) => addr1(6 downto 0),
      clk => clk,
      cs => cs,
      data1(7 downto 0) => data1(7 downto 0),
      data_ready => data_ready,
      en => en,
      rst => rst
    );
end STRUCTURE;
