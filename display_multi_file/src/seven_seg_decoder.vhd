library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Common-anode seven-segment decoder with active-low segment outputs.
-- seg(7 downto 1) drives the seven segments, and seg(0) drives the decimal point.
entity seven_seg_decoder is
    port (
        digit      : in  integer range 0 to 9;
        decimal_on : in  std_logic;
        seg        : out std_logic_vector(7 downto 0)
    );
end seven_seg_decoder;

architecture Behavioral of seven_seg_decoder is
begin
    process(digit, decimal_on)
        variable segment_pattern : std_logic_vector(6 downto 0);
    begin
        case digit is
            when 0 => segment_pattern := "0000001";
            when 1 => segment_pattern := "1001111";
            when 2 => segment_pattern := "0010010";
            when 3 => segment_pattern := "0000110";
            when 4 => segment_pattern := "1001100";
            when 5 => segment_pattern := "0100100";
            when 6 => segment_pattern := "0100000";
            when 7 => segment_pattern := "0001111";
            when 8 => segment_pattern := "0000000";
            when 9 => segment_pattern := "0000100";
            when others => segment_pattern := "1111111";
        end case;

        -- The decimal point is also active-low.
        seg <= segment_pattern & (not decimal_on);
    end process;
end Behavioral;
