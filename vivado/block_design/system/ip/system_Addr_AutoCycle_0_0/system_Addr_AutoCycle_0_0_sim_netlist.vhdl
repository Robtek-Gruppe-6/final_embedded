-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
-- --------------------------------------------------------------------------------
-- Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
-- Date        : Thu Nov 26 11:31:06 2026
-- Host        : ChristofferBJ running 64-bit major release  (build 9200)
-- Command     : write_vhdl -force -mode funcsim
--               c:/Users/Chris/Documents/Repo/final_embedded/vivado/block_design/system/ip/system_Addr_AutoCycle_0_0/system_Addr_AutoCycle_0_0_sim_netlist.vhdl
-- Design      : system_Addr_AutoCycle_0_0
-- Purpose     : This VHDL netlist is a functional simulation representation of the design and should not be modified or
--               synthesized. This netlist cannot be used for SDF annotated simulation.
-- Device      : xc7z020clg400-1
-- --------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_Addr_AutoCycle_0_0_Addr_AutoCycle is
  port (
    addr : out STD_LOGIC_VECTOR ( 3 downto 0 );
    advance : in STD_LOGIC;
    en : in STD_LOGIC;
    clk : in STD_LOGIC;
    rst : in STD_LOGIC
  );
  attribute ORIG_REF_NAME : string;
  attribute ORIG_REF_NAME of system_Addr_AutoCycle_0_0_Addr_AutoCycle : entity is "Addr_AutoCycle";
end system_Addr_AutoCycle_0_0_Addr_AutoCycle;

architecture STRUCTURE of system_Addr_AutoCycle_0_0_Addr_AutoCycle is
  signal \^addr\ : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal \position[0]_i_1_n_0\ : STD_LOGIC;
  signal \position[1]_i_1_n_0\ : STD_LOGIC;
  signal \position[2]_i_1_n_0\ : STD_LOGIC;
  signal \position[3]_i_1_n_0\ : STD_LOGIC;
  signal \position[3]_i_2_n_0\ : STD_LOGIC;
  attribute SOFT_HLUTNM : string;
  attribute SOFT_HLUTNM of \position[2]_i_1\ : label is "soft_lutpair0";
  attribute SOFT_HLUTNM of \position[3]_i_2\ : label is "soft_lutpair0";
begin
  addr(3 downto 0) <= \^addr\(3 downto 0);
\position[0]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"7"
    )
        port map (
      I0 => \^addr\(0),
      I1 => en,
      O => \position[0]_i_1_n_0\
    );
\position[1]_i_1\: unisim.vcomponents.LUT3
    generic map(
      INIT => X"28"
    )
        port map (
      I0 => en,
      I1 => \^addr\(0),
      I2 => \^addr\(1),
      O => \position[1]_i_1_n_0\
    );
\position[2]_i_1\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"0AA0A020"
    )
        port map (
      I0 => en,
      I1 => \^addr\(3),
      I2 => \^addr\(2),
      I3 => \^addr\(0),
      I4 => \^addr\(1),
      O => \position[2]_i_1_n_0\
    );
\position[3]_i_1\: unisim.vcomponents.LUT2
    generic map(
      INIT => X"B"
    )
        port map (
      I0 => advance,
      I1 => en,
      O => \position[3]_i_1_n_0\
    );
\position[3]_i_2\: unisim.vcomponents.LUT5
    generic map(
      INIT => X"28888808"
    )
        port map (
      I0 => en,
      I1 => \^addr\(3),
      I2 => \^addr\(2),
      I3 => \^addr\(0),
      I4 => \^addr\(1),
      O => \position[3]_i_2_n_0\
    );
\position_reg[0]\: unisim.vcomponents.FDPE
    generic map(
      INIT => '1'
    )
        port map (
      C => clk,
      CE => \position[3]_i_1_n_0\,
      D => \position[0]_i_1_n_0\,
      PRE => rst,
      Q => \^addr\(0)
    );
\position_reg[1]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => \position[3]_i_1_n_0\,
      CLR => rst,
      D => \position[1]_i_1_n_0\,
      Q => \^addr\(1)
    );
\position_reg[2]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => \position[3]_i_1_n_0\,
      CLR => rst,
      D => \position[2]_i_1_n_0\,
      Q => \^addr\(2)
    );
\position_reg[3]\: unisim.vcomponents.FDCE
    generic map(
      INIT => '0'
    )
        port map (
      C => clk,
      CE => \position[3]_i_1_n_0\,
      CLR => rst,
      D => \position[3]_i_2_n_0\,
      Q => \^addr\(3)
    );
end STRUCTURE;
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity system_Addr_AutoCycle_0_0 is
  port (
    clk : in STD_LOGIC;
    rst : in STD_LOGIC;
    en : in STD_LOGIC;
    advance : in STD_LOGIC;
    addr : out STD_LOGIC_VECTOR ( 3 downto 0 )
  );
  attribute NotValidForBitStream : boolean;
  attribute NotValidForBitStream of system_Addr_AutoCycle_0_0 : entity is true;
  attribute CHECK_LICENSE_TYPE : string;
  attribute CHECK_LICENSE_TYPE of system_Addr_AutoCycle_0_0 : entity is "system_Addr_AutoCycle_0_0,Addr_AutoCycle,{}";
  attribute DowngradeIPIdentifiedWarnings : string;
  attribute DowngradeIPIdentifiedWarnings of system_Addr_AutoCycle_0_0 : entity is "yes";
  attribute IP_DEFINITION_SOURCE : string;
  attribute IP_DEFINITION_SOURCE of system_Addr_AutoCycle_0_0 : entity is "module_ref";
  attribute X_CORE_INFO : string;
  attribute X_CORE_INFO of system_Addr_AutoCycle_0_0 : entity is "Addr_AutoCycle,Vivado 2026.1";
end system_Addr_AutoCycle_0_0;

architecture STRUCTURE of system_Addr_AutoCycle_0_0 is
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
inst: entity work.system_Addr_AutoCycle_0_0_Addr_AutoCycle
     port map (
      addr(3 downto 0) => addr(3 downto 0),
      advance => advance,
      clk => clk,
      en => en,
      rst => rst
    );
end STRUCTURE;
