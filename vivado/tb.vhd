library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use work.cnn_data_pkg.all;

entity tb is
end entity tb;

architecture sim of tb is
    signal clk, btn : std_logic := '0';
    signal sw, led  : std_logic_vector(7 downto 0) := (others => '0');

    function image_time return time is         -- Time for one image (FP32 is an estimate)
    begin
        if FP32 then return 25 ms; else return 3500 us; end if;
    end function;
begin
    clk <= not clk after 5 ns;
    uut : entity work.cnn_system_wrapper port map (clk => clk, btn_start => btn, sw => sw, led => led);

    process
        variable errors : natural := 0;
    begin
        wait for 500 ns;
        for n in 0 to N_IMAGES - 1 loop                        -- Every image, one at a time
            sw <= '0' & std_logic_vector(to_unsigned(n, 7));
            btn <= '1'; wait for 200 ns; btn <= '0';
            wait for image_time;
            report "Image " & integer'image(n) &
                   ": FPGA " & integer'image(to_integer(unsigned(led(3 downto 0)))) &
                   " | expected " & integer'image(EXPECTED(n)) &
                   " | label " & integer'image(LABELS(n));
            if to_integer(unsigned(led(3 downto 0))) /= EXPECTED(n) then
                report "MISMATCH on image " & integer'image(n) severity error;
                errors := errors + 1;
            end if;
        end loop;
        if errors = 0 then report "PASS"; else report "FAIL: " & integer'image(errors) & " mismatches" severity error; end if;
        stop(0);
        wait;
    end process;
end architecture sim;