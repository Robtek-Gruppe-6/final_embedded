----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/18/2020 01:23:46 PM
-- Design Name: 
-- Module Name: Addr_ctrl - Behavioral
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
use ieee.std_logic_arith.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Addr_ctrl is
    Port ( clk  : in STD_LOGIC;
           addr : in std_logic_vector(3 downto 0);
           dout : out std_logic_vector(7 downto 0));
end Addr_ctrl;

architecture Behavioral of Addr_ctrl is
type rom_type is array (0 to 15) of std_logic_vector(7 downto 0);
constant rom : rom_type := (
    x"0F", -- [0] WHO_AM_I -> always returns 0x6C; use as sanity check
    x"28", -- [1] OUTX_L_A accel X low byte
    x"29", -- [2] OUTX_H_A accel X high byte
    x"2A", -- [3] OUTY_L_A accel Y low byte
    x"2B", -- [4] OUTY_H_A accel Y high byte
    x"2C", -- [5] OUTZ_L_A accel Z low byte
    x"2D", -- [6] OUTZ_H_A accel Z high byte
    x"22", -- [7] OUTX_L_G gyro X low byte
    x"23", -- [8] OUTX_H_G gyro X high byte
    x"24", -- [9] OUTY_L_G gyro Y low byte
    x"25", -- [10] OUTY_H_G gyro Y high byte
    x"26", -- [11] OUTZ_L_G gyro Z low byte
    x"27", -- [12] OUTZ_H_G gyro Z high byte
    x"1E", -- [13] STATUS_REG
    x"0F", -- [14] WHO_AM_I (repeated as     end-of-list marker)
    x"0F" -- [15] WHO_AM_I
);
BEGIN
    process(clk)
    begin
        if(rising_edge(clk))then
        dout<=rom(conv_integer(unsigned(addr)));
    end if;
end process;

end Behavioral;