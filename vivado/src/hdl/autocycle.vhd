library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Addr_AutoCycle is
    Port (
        clk     : in  STD_LOGIC;
        rst     : in  STD_LOGIC;
        en      : in  STD_LOGIC;                        -- same signal as IMU_SPI/en
        advance : in  STD_LOGIC;                        
        addr    : out STD_LOGIC_VECTOR(3 downto 0)
    );
end Addr_AutoCycle;

architecture Behavioral of Addr_AutoCycle is
    
    
    signal position : integer range 1 to 12 := 1;   
begin

    process(clk, rst)
    begin
        if (rst = '1') then
            position <= 1;
        elsif rising_edge(clk) then
            if en = '0' then
                position <= 1;              -- not recording: always start a frame at byte 1
            elsif advance = '1' then
                if position = 12 then
                    position <= 1;
                else
                    position <= position + 1;
                end if;
            end if;
        end if;
    end process;

    addr <= std_logic_vector(to_unsigned(position, 4));

end Behavioral;