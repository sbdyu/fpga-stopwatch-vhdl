library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Button synchronizer and debounce module.
-- The button is active-low by default. A stable press generates a one-clock-cycle press_pulse.
entity button_debounce is
    generic (
        CLK_FREQ_HZ : positive := 50_000_000;
        DEBOUNCE_MS : positive := 10;
        ACTIVE_LEVEL : std_logic := '0'
    );
    port (
        clk         : in  std_logic;
        button_in   : in  std_logic;
        press_pulse : out std_logic
    );
end button_debounce;

architecture Behavioral of button_debounce is
    constant DEBOUNCE_COUNT_MAX : natural :=
        (CLK_FREQ_HZ / 1000) * DEBOUNCE_MS - 1;

    signal sync_ff1     : std_logic := not ACTIVE_LEVEL;
    signal sync_ff2     : std_logic := not ACTIVE_LEVEL;
    signal stable_state : std_logic := not ACTIVE_LEVEL;
    signal counter      : natural range 0 to DEBOUNCE_COUNT_MAX := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- Two-stage synchronizer reduces the risk of metastability from the asynchronous button input.
            sync_ff1 <= button_in;
            sync_ff2 <= sync_ff1;

            press_pulse <= '0';

            if sync_ff2 = stable_state then
                counter <= 0;
            else
                if counter = DEBOUNCE_COUNT_MAX then
                    stable_state <= sync_ff2;
                    counter <= 0;

                    if sync_ff2 = ACTIVE_LEVEL then
                        press_pulse <= '1';
                    end if;
                else
                    counter <= counter + 1;
                end if;
            end if;
        end if;
    end process;
end Behavioral;
