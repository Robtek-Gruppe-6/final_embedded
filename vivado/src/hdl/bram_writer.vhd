----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 23.09.2026 11:36:05
-- Design Name: 
-- Module Name: bram_writer - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity bram_writer is
    generic (
        ADDR_WIDTH : integer := 12
    );
    port (
        clk        : in  std_logic;
        rst        : in  std_logic;

        -- Recording enable (debounced button, synchronous to clk)
        rec_active : in  std_logic;

        -- IMU
        imu_data   : in  std_logic_vector(7 downto 0);
        data_valid : in  std_logic;

        -- BRAM
        bram_clk   : out std_logic;
        bram_en    : out std_logic;
        bram_we    : out std_logic_vector(3 downto 0);
        bram_addr  : out std_logic_vector(ADDR_WIDTH-1 downto 0);
        bram_din   : out std_logic_vector(31 downto 0)
    );
end bram_writer;

architecture Behavioral of bram_writer is


    signal addr_cnt : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');

    signal addr_reg : unsigned(ADDR_WIDTH-1 downto 0) := (others => '0');
    signal data_reg : std_logic_vector(7 downto 0)    := (others => '0');
    signal we_reg   : std_logic := '0';

    signal rec_prev : std_logic := '0';

begin

    bram_clk <= clk;
    bram_en  <= '1';

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                addr_cnt <= (others => '0');
                addr_reg <= (others => '0');
                data_reg <= (others => '0');
                we_reg   <= '0';
                rec_prev <= '0';
            else
                rec_prev <= rec_active;

                if rec_active = '1' and rec_prev = '0' then
                    -- new recording: start again at address 0
                    addr_cnt <= (others => '0');
                    we_reg   <= '0';
                else
                    we_reg <= data_valid and rec_active;

                    if data_valid = '1' and rec_active = '1' then
                        data_reg <= imu_data;
                        addr_reg <= addr_cnt;    
                            if addr_cnt = to_unsigned(1019, ADDR_WIDTH) then
                            addr_cnt <= (others => '0');   
                        else
                            addr_cnt <= addr_cnt + 1;
                        end if;
                    end if;
                end if;
            end if;
        end if;
    end process;

    
    bram_we   <= "1111" when we_reg = '1' else "0000";
    bram_addr <= std_logic_vector(shift_left(addr_reg, 2));
    bram_din  <= x"000000" & data_reg;

end Behavioral;