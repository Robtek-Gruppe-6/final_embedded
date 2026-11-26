----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01.10.2026 14:33:58
-- Design Name: 
-- Module Name: Addr_ctrl_comb - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Addr_ctrl_comb is
        Port (
               addr : in std_logic_vector(3 downto 0);
               dout : out std_logic_vector(7 downto 0));
end Addr_ctrl_comb;

architecture Behavioral of Addr_ctrl_comb is
    type rom_type is array (0 to 15) of std_logic_vector(7 downto 0);

    constant rom : rom_type := (
        x"0F",
        x"28",
        x"29",
        x"2A",
        x"2B",
        x"2C",
        x"2D",
        x"22",
        x"23",
        x"24",
        x"25",
        x"26",
        x"27",
        x"1E",
        x"0F",
        x"0F"
    );
begin


end Behavioral;
