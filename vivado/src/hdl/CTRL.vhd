library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity CTRL is
    Port (
        clk        : in  STD_LOGIC;
        rst        : in  STD_LOGIC;
        en         : in  STD_LOGIC;

        addr1      : in  STD_LOGIC_VECTOR(7 downto 0);

        data1      : out STD_LOGIC_VECTOR(7 downto 0);
        data_ready : out STD_LOGIC;

        cs         : out STD_LOGIC;
        SCLK       : out STD_LOGIC;
        MOSI       : out STD_LOGIC;
        MISO       : in  STD_LOGIC
    );
end CTRL;


architecture fsm_ctrl of CTRL is

    ------------------------------------------------------------------------
    -- Internal signals
    ------------------------------------------------------------------------

    signal addr_reg : STD_LOGIC_VECTOR(7 downto 0)
        := (others => '0');

    signal data_reg : STD_LOGIC_VECTOR(7 downto 0)
        := (others => '0');


    -- 16-bit configuration word:
    --
    -- First byte  = register address
    -- Second byte = value written to register
    --
    signal addr_reg_conf : STD_LOGIC_VECTOR(15 downto 0)
        := (others => '0');


    signal count : unsigned(2 downto 0)
        := (others => '0');

    signal count_conf : unsigned(3 downto 0)
        := (others => '0');


    ------------------------------------------------------------------------
    -- Configuration control
    ------------------------------------------------------------------------

    -- Goes high when BOTH accelerometer and gyro have been configured
    signal conf_flag : STD_LOGIC := '0';

    -- 0 = configure accelerometer
    -- 1 = configure gyroscope
    signal cfg_step : STD_LOGIC := '0';


    ------------------------------------------------------------------------
    -- FSM states
    ------------------------------------------------------------------------

    TYPE STATE_TYPE IS (
        s0,
        s1,
        s2,
        s3,
        s4,
        s5,
        s6,

        s_conf_1,
        s_conf_2,
        s_conf_3
    );


    signal current_state : STATE_TYPE;
    signal next_state    : STATE_TYPE;


    ATTRIBUTE state_vector : string;
    ATTRIBUTE state_vector OF fsm_ctrl : ARCHITECTURE
        IS "current_state";


begin


    ------------------------------------------------------------------------
    -- CLOCKED PROCESS
    ------------------------------------------------------------------------

    clocked : process(clk, rst)
    begin

        if rst = '1' then

            current_state <= s0;

            count      <= (others => '0');
            count_conf <= (others => '0');

            addr_reg      <= (others => '0');
            addr_reg_conf <= (others => '0');
            data_reg      <= (others => '0');

            conf_flag <= '0';
            cfg_step  <= '0';


        elsif rising_edge(clk) then

            current_state <= next_state;


            case current_state is


                ----------------------------------------------------------------
                -- IDLE
                ----------------------------------------------------------------

                when s0 =>

                    count      <= (others => '0');
                    count_conf <= (others => '0');

                    addr_reg      <= (others => '1');
                    addr_reg_conf <= (others => '0');
                    data_reg      <= (others => '0');


                ----------------------------------------------------------------
                -- Load IMU register address
                ----------------------------------------------------------------

                when s1 =>

                    -- MSB = 1 means SPI read
                    addr_reg <= '1' & addr1(6 downto 0);


                ----------------------------------------------------------------
                -- Send register address
                ----------------------------------------------------------------

                when s2 =>

                    addr_reg <= addr_reg(6 downto 0) & '0';
                    count    <= count + 1;


                ----------------------------------------------------------------
                -- Delay / turnaround
                ----------------------------------------------------------------

                when s3 =>

                    count <= count + 1;


                ----------------------------------------------------------------
                -- Receive data from MISO
                ----------------------------------------------------------------

                when s4 =>

                    data_reg <= data_reg(6 downto 0) & MISO;
                    count    <= count + 1;


                ----------------------------------------------------------------
                -- Configuration start
                ----------------------------------------------------------------

                when s_conf_1 =>

                    if cfg_step = '0' then

                        --------------------------------------------------------
                        -- ACCELEROMETER
                        --
                        -- Register 0x10 = CTRL1_XL
                        -- Value    0x40
                        --------------------------------------------------------

                        addr_reg_conf <= x"1040";

                    else

                        --------------------------------------------------------
                        -- GYROSCOPE
                        --
                        -- Register 0x11 = CTRL2_G
                        -- Value    0x40
                        --------------------------------------------------------

                        addr_reg_conf <= x"1140";

                    end if;


                ----------------------------------------------------------------
                -- Shift configuration word out
                ----------------------------------------------------------------

                when s_conf_2 =>

                    addr_reg_conf <= addr_reg_conf(14 downto 0) & '0';

                    count_conf <= count_conf + 1;


                ----------------------------------------------------------------
                -- Finish configuration transaction
                ----------------------------------------------------------------

                when s_conf_3 =>

                    if count_conf = 14 then

                        count_conf <= (others => '0');


                        if cfg_step = '0' then

                            ----------------------------------------------------
                            -- First configuration finished.
                            --
                            -- Accelerometer is configured.
                            -- Next configuration will be gyro.
                            ----------------------------------------------------

                            cfg_step <= '1';

                        else

                            ----------------------------------------------------
                            -- Second configuration finished.
                            --
                            -- Both accelerometer and gyro are now configured.
                            ----------------------------------------------------

                            conf_flag <= '1';

                        end if;

                    else

                        count_conf <= count_conf + 1;

                    end if;


                when others =>

                    null;

            end case;

        end if;

    end process clocked;



    ------------------------------------------------------------------------
    -- NEXT STATE LOGIC
    ------------------------------------------------------------------------

    nextstate : process(
        current_state,
        en,
        count,
        count_conf,
        conf_flag
    )
    begin

        case current_state is


            ----------------------------------------------------------------
            -- IDLE
            ----------------------------------------------------------------

            when s0 =>
                if conf_flag = '0' then
                    next_state <= s_conf_1;      -- still configure the IMU regardless of the button
                elsif en = '1' then
                    next_state <= s1;            -- start a read only while en is high
                else
                    next_state <= s0;            -- idle, CS stays high
                end if;


                ------------------------------------------------------------
                -- Configuration finished.
                -- Start a normal register read when enabled.
                ------------------------------------------------------------

            ----------------------------------------------------------------
            -- Normal SPI read
            ----------------------------------------------------------------

            when s1 =>

                next_state <= s2;


            when s2 =>

                if count = 7 then

                    next_state <= s3;

                else

                    next_state <= s2;

                end if;


            when s3 =>

                if count = 7 then

                    next_state <= s4;

                else

                    next_state <= s3;

                end if;


            when s4 =>

                if count = 7 then

                    next_state <= s5;

                else

                    next_state <= s4;

                end if;


            when s5 =>

                next_state <= s6;


            when s6 =>

                next_state <= s0;


            ----------------------------------------------------------------
            -- Configuration
            ----------------------------------------------------------------

            when s_conf_1 =>

                next_state <= s_conf_2;


            when s_conf_2 =>

                if count_conf = 15 then

                    next_state <= s_conf_3;

                else

                    next_state <= s_conf_2;

                end if;


            when s_conf_3 =>

                if count_conf = 14 then

                    --------------------------------------------------------
                    -- Return to s0.
                    --
                    -- This is important because s0 raises CS.
                    --
                    -- After first configuration:
                    --     cfg_step = 1
                    --     conf_flag = 0
                    --
                    -- so s0 starts another configuration.
                    --
                    -- After second configuration:
                    --     conf_flag = 1
                    --
                    -- so normal reading can begin.
                    --------------------------------------------------------

                    next_state <= s0;

                else

                    next_state <= s_conf_3;

                end if;


            when others =>

                next_state <= s0;

        end case;

    end process nextstate;



    ------------------------------------------------------------------------
    -- OUTPUT LOGIC
    ------------------------------------------------------------------------

    output : process(
        current_state,
        clk,
        addr_reg,
        data_reg,
        addr_reg_conf
    )
    begin

        case current_state is


            ----------------------------------------------------------------
            -- IDLE
            ----------------------------------------------------------------

            when s0 =>

                cs         <= '1';
                MOSI       <= '0';
                data1      <= (others => '0');
                SCLK       <= '0';
                data_ready <= '0';


            ----------------------------------------------------------------
            -- Start normal SPI read
            ----------------------------------------------------------------

            when s1 =>

                cs <= '0';


            ----------------------------------------------------------------
            -- Send register address
            ----------------------------------------------------------------

            when s2 =>

                MOSI <= addr_reg(7);
                SCLK <= not clk;
                cs   <= '0';


            ----------------------------------------------------------------
            -- Delay
            ----------------------------------------------------------------

            when s3 =>

                SCLK <= '1';
                cs   <= '0';


            ----------------------------------------------------------------
            -- Receive data
            ----------------------------------------------------------------

            when s4 =>

                SCLK <= not clk;
                cs   <= '0';


            ----------------------------------------------------------------
            -- Data byte ready
            ----------------------------------------------------------------

            when s5 =>

                SCLK       <= '1';
                data1      <= data_reg;
                data_ready <= '1';


            ----------------------------------------------------------------
            -- End transaction
            ----------------------------------------------------------------

            when s6 =>

                SCLK       <= '1';
                data1      <= data_reg;
                data_ready <= '0';


            ----------------------------------------------------------------
            -- Start configuration SPI transaction
            ----------------------------------------------------------------

            when s_conf_1 =>

                cs <= '0';


            ----------------------------------------------------------------
            -- Send 16 configuration bits
            ----------------------------------------------------------------

            when s_conf_2 =>

                MOSI <= addr_reg_conf(15);
                SCLK <= not clk;
                cs   <= '0';


            ----------------------------------------------------------------
            -- Finish configuration
            ----------------------------------------------------------------

            when s_conf_3 =>

                SCLK <= '1';


            when others =>

                null;

        end case;

    end process output;


end fsm_ctrl;