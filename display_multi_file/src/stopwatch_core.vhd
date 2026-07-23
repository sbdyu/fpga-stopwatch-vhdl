library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Stopwatch core:
-- The first press clears and starts the timer; the second press stops and saves the result.
entity stopwatch_core is
    generic (
        CLK_FREQ_HZ : positive := 50_000_000
    );
    port (
        clk              : in  std_logic;
        start_stop_pulse : in  std_logic;

        current_msec     : out unsigned(9 downto 0);
        current_sec      : out unsigned(5 downto 0);
        current_min      : out unsigned(3 downto 0);

        saved_msec       : out unsigned(9 downto 0);
        saved_sec        : out unsigned(5 downto 0);
        saved_min        : out unsigned(3 downto 0);
        running          : out std_logic
    );
end stopwatch_core;

architecture Behavioral of stopwatch_core is
    constant CLOCKS_PER_MSEC : positive := CLK_FREQ_HZ / 1000;

    signal tick_counter : natural range 0 to CLOCKS_PER_MSEC - 1 := 0;

    signal msec_i       : unsigned(9 downto 0) := (others => '0');
    signal sec_i        : unsigned(5 downto 0) := (others => '0');
    signal min_i        : unsigned(3 downto 0) := (others => '0');

    signal saved_msec_i : unsigned(9 downto 0) := (others => '0');
    signal saved_sec_i  : unsigned(5 downto 0) := (others => '0');
    signal saved_min_i  : unsigned(3 downto 0) := (others => '0');

    signal running_i    : std_logic := '0';
begin
    current_msec <= msec_i;
    current_sec  <= sec_i;
    current_min  <= min_i;

    saved_msec <= saved_msec_i;
    saved_sec  <= saved_sec_i;
    saved_min  <= saved_min_i;
    running    <= running_i;

    process(clk)
    begin
        if rising_edge(clk) then
            if start_stop_pulse = '1' then
                if running_i = '0' then
                    -- Start a new timing cycle from zero while preserving the previously saved result.
                    running_i    <= '1';
                    tick_counter <= 0;
                    msec_i       <= (others => '0');
                    sec_i        <= (others => '0');
                    min_i        <= (others => '0');
                else
                    -- Stop the timer and latch the current result.
                    running_i    <= '0';
                    saved_msec_i <= msec_i;
                    saved_sec_i  <= sec_i;
                    saved_min_i  <= min_i;
                end if;

            elsif running_i = '1' then
                if tick_counter = CLOCKS_PER_MSEC - 1 then
                    tick_counter <= 0;

                    if msec_i = to_unsigned(999, msec_i'length) then
                        msec_i <= (others => '0');

                        if sec_i = to_unsigned(59, sec_i'length) then
                            sec_i <= (others => '0');

                            -- Minutes use 4 bits and wrap from 15 back to 0.
                            if min_i = to_unsigned(15, min_i'length) then
                                min_i <= (others => '0');
                            else
                                min_i <= min_i + 1;
                            end if;
                        else
                            sec_i <= sec_i + 1;
                        end if;
                    else
                        msec_i <= msec_i + 1;
                    end if;
                else
                    tick_counter <= tick_counter + 1;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
