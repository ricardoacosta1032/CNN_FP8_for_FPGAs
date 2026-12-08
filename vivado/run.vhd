library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cnn_data_pkg.all;

-- SW7 up: run all images, LEDs = number correct. SW7 down: run image SW6-SW0, LEDs = digit.
entity run is
    port (
        clk       : in  std_logic;
        btn_start : in  std_logic;
        sw        : in  std_logic_vector(7 downto 0);
        done      : in  std_logic;
        digit     : in  std_logic_vector(3 downto 0);
        start     : out std_logic;
        img_sel   : out std_logic_vector(6 downto 0);
        led       : out std_logic_vector(7 downto 0)
    );
end entity run;

architecture rtl of run is
    type state_t is (IDLE, GO, GAP, WAIT_DONE);
    signal st      : state_t := IDLE;
    signal b_sync  : std_logic_vector(2 downto 0) := "000";
    signal press, start_r, all_mode, all_done : std_logic := '0';
    signal idx, correct : natural range 0 to 127 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            b_sync  <= b_sync(1 downto 0) & btn_start;     -- Button synchronizer
            press   <= b_sync(1) and not b_sync(2);         -- One pulse per press
            start_r <= '0';
            case st is
                when IDLE =>
                    if press = '1' then
                        all_mode <= sw(7);
                        all_done <= '0';
                        correct  <= 0;
                        if sw(7) = '1' then idx <= 0;
                        elsif to_integer(unsigned(sw(6 downto 0))) < N_IMAGES then idx <= to_integer(unsigned(sw(6 downto 0)));
                        else idx <= N_IMAGES - 1; end if;
                        st <= GO;
                    end if;
                when GO =>
                    start_r <= '1';
                    st <= GAP;
                when GAP =>                                 -- One clock for the core to clear done
                    st <= WAIT_DONE;
                when WAIT_DONE =>
                    if done = '1' then
                        st <= IDLE;
                        if all_mode = '1' then
                            if to_integer(unsigned(digit)) = LABELS(idx) then correct <= correct + 1; end if;
                            if idx = N_IMAGES - 1 then all_done <= '1';
                            else idx <= idx + 1; st <= GO; end if;
                        end if;
                    end if;
            end case;
        end if;
    end process;

    start   <= start_r;
    img_sel <= std_logic_vector(to_unsigned(idx, 7));
    led <= '1' & std_logic_vector(to_unsigned(correct, 7)) when all_done = '1' else
           "0000" & digit                                  when all_mode = '0' and done = '1' else
           (others => '0');
end architecture rtl;