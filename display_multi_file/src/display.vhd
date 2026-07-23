library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

-- Top-level module: connects all submodules.
entity display is
    port (
        clk : in  std_logic;
        bt  : in  std_logic;
        seg : out std_logic_vector(7 downto 0);
        dig : out std_logic_vector(7 downto 0);
        led : out std_logic_vector(3 downto 0)
    );
end display;

architecture Structural of display is
    component button_debounce is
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
    end component;

    component stopwatch_core is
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
    end component;

    component display_scanner is
        generic (
            CLK_FREQ_HZ  : positive := 50_000_000;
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
    end component;

    component seven_seg_decoder is
        port (
            digit      : in  integer range 0 to 9;
            decimal_on : in  std_logic;
            seg        : out std_logic_vector(7 downto 0)
        );
    end component;

    signal press_pulse  : std_logic;
    signal running_s    : std_logic;

    signal current_msec : unsigned(9 downto 0);
    signal current_sec  : unsigned(5 downto 0);
    signal current_min  : unsigned(3 downto 0);

    signal saved_msec   : unsigned(9 downto 0);
    signal saved_sec    : unsigned(5 downto 0);
    signal saved_min    : unsigned(3 downto 0);

    signal digit_value  : integer range 0 to 9;
    signal decimal_on   : std_logic;
begin
    u_button : button_debounce
        generic map (
            CLK_FREQ_HZ => 50_000_000,
            DEBOUNCE_MS => 10,
            ACTIVE_LEVEL => '0'
        )
        port map (
            clk         => clk,
            button_in   => bt,
            press_pulse => press_pulse
        );

    u_stopwatch : stopwatch_core
        generic map (
            CLK_FREQ_HZ => 50_000_000
        )
        port map (
            clk              => clk,
            start_stop_pulse => press_pulse,
            current_msec     => current_msec,
            current_sec      => current_sec,
            current_min      => current_min,
            saved_msec       => saved_msec,
            saved_sec        => saved_sec,
            saved_min        => saved_min,
            running          => running_s
        );

    u_scanner : display_scanner
        generic map (
            CLK_FREQ_HZ  => 50_000_000,
            SCAN_STEP_HZ => 1000
        )
        port map (
            clk          => clk,
            current_msec => current_msec,
            current_sec  => current_sec,
            saved_msec   => saved_msec,
            saved_sec    => saved_sec,
            digit_value  => digit_value,
            decimal_on   => decimal_on,
            dig          => dig
        );

    u_decoder : seven_seg_decoder
        port map (
            digit      => digit_value,
            decimal_on => decimal_on,
            seg        => seg
        );

    -- As in the original design, the four LEDs display the saved minute value.
    led <= std_logic_vector(saved_min);
end Structural;
