library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Eight-digit seven-segment display scanning module.
-- DIG outputs are active-low:
-- DIG0 to DIG3 show the current time; DIG4 to DIG7 show the saved result.
entity display_scanner is
    generic (
        CLK_FREQ_HZ : positive := 50_000_000;
        SCAN_STEP_HZ : positive := 1000
    );
    port (
        clk          : in  std_logic;

        current_msec : in  unsigned(9 downto 0);
        current_sec  : in  unsigned(5 downto 0);
        saved_msec   : in  unsigned(9 downto 0);
        saved_sec    : in  unsigned(5 downto 0);

        digit_value  : out integer range 0 to 9;
        decimal_on   : out std_logic;
        dig          : out std_logic_vector(7 downto 0)
    );
end display_scanner;

architecture Behavioral of display_scanner is
    constant CLOCKS_PER_SCAN_STEP : positive := CLK_FREQ_HZ / SCAN_STEP_HZ;

    signal scan_counter : natural range 0 to CLOCKS_PER_SCAN_STEP - 1 := 0;
    signal scan_index   : unsigned(2 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if scan_counter = CLOCKS_PER_SCAN_STEP - 1 then
                scan_counter <= 0;
                scan_index <= scan_index + 1;
            else
                scan_counter <= scan_counter + 1;
            end if;
        end if;
    end process;

    process(scan_index, current_msec, current_sec, saved_msec, saved_sec)
        variable current_msec_int : integer range 0 to 1023;
        variable current_sec_int  : integer range 0 to 63;
        variable saved_msec_int   : integer range 0 to 1023;
        variable saved_sec_int    : integer range 0 to 63;
    begin
        current_msec_int := to_integer(current_msec);
        current_sec_int  := to_integer(current_sec);
        saved_msec_int   := to_integer(saved_msec);
        saved_sec_int    := to_integer(saved_sec);

        decimal_on <= '0';

        case scan_index is
            when "000" =>
                dig <= "11111110";
                digit_value <= (current_msec_int / 10) mod 10;

            when "001" =>
                dig <= "11111101";
                digit_value <= (current_msec_int / 100) mod 10;

            when "010" =>
                dig <= "11111011";
                digit_value <= current_sec_int mod 10;
                decimal_on <= '1';

            when "011" =>
                dig <= "11110111";
                digit_value <= (current_sec_int / 10) mod 10;

            when "100" =>
                dig <= "11101111";
                digit_value <= (saved_msec_int / 10) mod 10;

            when "101" =>
                dig <= "11011111";
                digit_value <= (saved_msec_int / 100) mod 10;

            when "110" =>
                dig <= "10111111";
                digit_value <= saved_sec_int mod 10;
                decimal_on <= '1';

            when "111" =>
                dig <= "01111111";
                digit_value <= (saved_sec_int / 10) mod 10;

            when others =>
                dig <= (others => '1');
                digit_value <= 0;
        end case;
    end process;
end Behavioral;
