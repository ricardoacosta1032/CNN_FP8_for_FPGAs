library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cnn_data_pkg.all;

-- One image: conv1 -> ReLU -> pool -> conv2 -> ReLU -> pool -> fc -> largest score is the digit
-- FP8 file:  exact FP8 products, rounded back to FP8 after each conv layer
-- FP32 file: FP32 multiply and add in AMD's floating-point blocks (fp_mul, fp_add)
entity cnn is
    port (
        clk      : in  std_logic;
        start    : in  std_logic;
        img_sel  : in  std_logic_vector(6 downto 0);
        pixel    : in  std_logic_vector(31 downto 0);
        weight   : in  std_logic_vector(31 downto 0);
        img_addr : out std_logic_vector(16 downto 0);
        w_addr   : out std_logic_vector(11 downto 0);
        mul_a    : out std_logic_vector(31 downto 0);
        mul_b    : out std_logic_vector(31 downto 0);
        mul_go   : out std_logic;
        mul_res  : in  std_logic_vector(31 downto 0);
        mul_ok   : in  std_logic;
        add_a    : out std_logic_vector(31 downto 0);
        add_b    : out std_logic_vector(31 downto 0);
        add_go   : out std_logic;
        add_res  : in  std_logic_vector(31 downto 0);
        add_ok   : in  std_logic;
        done     : out std_logic;
        digit    : out std_logic_vector(3 downto 0)
    );
end entity cnn;

architecture rtl of cnn is
    constant P1 : natural := (IMG_SIZE - K_SIZE + 1) / 2;    -- Size after conv1 + pool
    constant P2 : natural := (P1 - K_SIZE + 1) / 2;          -- Size after conv2 + pool
    constant W2 : natural := C1 * K_SIZE * K_SIZE;           -- First conv2 weight
    constant WF : natural := W2 + C2 * C1 * K_SIZE * K_SIZE; -- First fc weight

    -- FP32 bits -> a number that sorts in the same order as the FP32 value (for max pool and argmax)
    function key(x : std_logic_vector(31 downto 0)) return unsigned is
    begin
        if x(31) = '1' then return not unsigned(x); else return unsigned(x) xor x"80000000"; end if;
    end function;

    type state_t is (IDLE, ADDR, READ, DECODE, MUL, ADD, MUL32, MUL32_WAIT, ADD32_WAIT, NEXT_TERM, POOL, FP8, STORE);
    signal state : state_t := IDLE;

    signal f1 : data_array(0 to C1 * P1 * P1 - 1) := (others => (others => '0'));   -- conv1 results (8 bits FP8, 32 bits FP32)
    signal f2 : data_array(0 to C2 * P2 * P2 - 1) := (others => (others => '0'));   -- conv2 results
    signal sa : natural range 0 to 131071 := 0;                                       -- Store address, computed one clock early

    signal layer  : natural range 1 to 3 := 1;
    signal o, py, px, ch, r, c, j : natural range 0 to 4095 := 0;
    signal pp     : natural range 0 to 3 := 0;
    signal base, a : natural range 0 to 131071 := 0;
    signal w      : natural range 0 to 4095 := 0;
    signal fword  : std_logic_vector(31 downto 0) := (others => '0');
    signal best_o : natural range 0 to 15 := 0;
    signal done_r : std_logic := '0';
    -- FP8 path
    signal av, wv : integer range -229376 to 229376 := 0;
    signal prod, acc, best : signed(47 downto 0) := (others => '0');
    signal code, half : natural range 0 to 127 := 0;
    -- FP32 path
    signal acc32, best32 : std_logic_vector(31 downto 0) := (others => '0');
    signal mul_a_r, mul_b_r, add_a_r, add_b_r : std_logic_vector(31 downto 0) := (others => '0');
    signal mul_go_r, add_go_r : std_logic := '0';
begin
    process(clk)
        variable last  : boolean;
        variable cand  : natural range 0 to 191;
        variable th    : signed(47 downto 0);
        variable value : std_logic_vector(31 downto 0);
    begin
        if rising_edge(clk) then
            mul_go_r <= '0';
            add_go_r <= '0';
            if layer = 1 then sa <= (o * P1 + py) * P1 + px;     -- Address ready before STORE (timing)
            else              sa <= (o * P2 + py) * P2 + px; end if;
            case state is

                when IDLE =>        -- Wait for start
                    if start = '1' then
                        base  <= to_integer(unsigned(img_sel)) * IMG_SIZE * IMG_SIZE;
                        layer <= 1; o <= 0; py <= 0; px <= 0; pp <= 0; ch <= 0; r <= 0; c <= 0; j <= 0;
                        acc   <= (others => '0');
                        acc32 <= (others => '0');
                        done_r <= '0';
                        state <= ADDR;
                    end if;

                when ADDR =>        -- Address of one input value and its weight
                    if layer = 1 then
                        a <= base + (2*py + pp/2 + r) * IMG_SIZE + (2*px + pp mod 2 + c);
                        w <= (o * K_SIZE + r) * K_SIZE + c;
                    elsif layer = 2 then
                        a <= (ch * P1 + 2*py + pp/2 + r) * P1 + (2*px + pp mod 2 + c);
                        w <= W2 + ((o * C1 + ch) * K_SIZE + r) * K_SIZE + c;
                    else
                        a <= j;
                        w <= WF + o * C2 * P2 * P2 + j;
                    end if;
                    state <= READ;

                when READ =>        -- Memories answer on the next clock
                    if layer = 2 then fword <= std_logic_vector(resize(unsigned(f1(a)), 32));
                    elsif layer = 3 then fword <= std_logic_vector(resize(unsigned(f2(a)), 32)); end if;
                    if FP32 then state <= MUL32; else state <= DECODE; end if;

                -- FP8 path --------------------------------------------------------------
                when DECODE =>      -- FP8 byte -> value x 512 (VAL table from Colab)
                    if layer = 1 then av <= VAL(to_integer(unsigned(pixel(7 downto 0))));
                    else              av <= VAL(to_integer(unsigned(fword(7 downto 0)))); end if;
                    wv <= VAL(to_integer(unsigned(weight(7 downto 0))));
                    state <= MUL;

                when MUL =>         -- Exact FP8 x FP8
                    prod  <= resize(to_signed(av, 19) * to_signed(wv, 19), 48);
                    state <= ADD;

                when ADD =>
                    acc   <= acc + prod;
                    state <= NEXT_TERM;

                -- FP32 path (AMD floating-point blocks) -----------------------------------
                when MUL32 =>       -- Send value x weight to fp_mul
                    if layer = 1 then mul_a_r <= pixel; else mul_a_r <= fword; end if;
                    mul_b_r  <= weight;
                    mul_go_r <= '1';
                    state    <= MUL32_WAIT;

                when MUL32_WAIT =>  -- Product ready: send sum + product to fp_add
                    if mul_ok = '1' then
                        add_a_r  <= acc32;
                        add_b_r  <= mul_res;
                        add_go_r <= '1';
                        state    <= ADD32_WAIT;
                    end if;

                when ADD32_WAIT =>  -- New sum ready
                    if add_ok = '1' then
                        acc32 <= add_res;
                        state <= NEXT_TERM;
                    end if;

                -- Both formats ------------------------------------------------------------
                when NEXT_TERM =>   -- Step to the next term of the sum
                    if layer = 3 then
                        last := (j = C2 * P2 * P2 - 1);
                        if last then j <= 0; else j <= j + 1; end if;
                    else
                        last := (c = K_SIZE - 1 and r = K_SIZE - 1 and (layer = 1 or ch = C1 - 1));
                        if    c < K_SIZE - 1 then c <= c + 1;
                        elsif r < K_SIZE - 1 then c <= 0; r <= r + 1;
                        elsif layer = 2 and ch < C1 - 1 then c <= 0; r <= 0; ch <= ch + 1;
                        else  c <= 0; r <= 0; ch <= 0;
                        end if;
                    end if;
                    if last then state <= POOL; else state <= ADDR; end if;

                when POOL =>        -- Sum done: keep the largest
                    acc   <= (others => '0');
                    acc32 <= (others => '0');
                    if layer = 3 then                                    -- fc: largest score
                        if FP32 then
                            if o = 0 or key(acc32) > key(best32) then best32 <= acc32; best_o <= o; end if;
                        else
                            if o = 0 or acc > best then best <= acc; best_o <= o; end if;
                        end if;
                        if o = N_OUT - 1 then done_r <= '1'; state <= IDLE;
                        else o <= o + 1; state <= ADDR; end if;
                    else                                                 -- conv: largest of 4 (max pool)
                        if FP32 then
                            if pp = 0 or key(acc32) > key(best32) then best32 <= acc32; end if;
                        else
                            if pp = 0 or acc > best then best <= acc; end if;
                        end if;
                        if pp = 3 then
                            pp <= 0;
                            if FP32 then state <= STORE; else code <= 0; half <= 64; state <= FP8; end if;
                        else
                            pp <= pp + 1; state <= ADDR;
                        end if;
                    end if;

                when FP8 =>         -- FP8 code = number of thresholds passed (7 steps). Negative -> 0 (ReLU)
                    cand := code + half;
                    if cand <= 126 then
                        if layer = 1 then th := TH1(cand); else th := TH2(cand); end if;
                        if best >= th then code <= cand; end if;
                    end if;
                    if half = 1 then state <= STORE; else half <= half / 2; end if;

                when STORE =>       -- Save the result (FP8 code, or FP32 value after ReLU), next output
                    if FP32 then
                        if best32(31) = '1' then value := (others => '0'); else value := best32; end if;
                    else
                        value := std_logic_vector(to_unsigned(code, 32));
                    end if;
                    state <= ADDR;
                    if layer = 1 then
                        f1(sa) <= value(f1(0)'range);
                        if    px < P1 - 1 then px <= px + 1;
                        elsif py < P1 - 1 then px <= 0; py <= py + 1;
                        elsif o  < C1 - 1 then px <= 0; py <= 0; o <= o + 1;
                        else  px <= 0; py <= 0; o <= 0; layer <= 2;
                        end if;
                    else
                        f2(sa) <= value(f2(0)'range);
                        if    px < P2 - 1 then px <= px + 1;
                        elsif py < P2 - 1 then px <= 0; py <= py + 1;
                        elsif o  < C2 - 1 then px <= 0; py <= 0; o <= o + 1;
                        else  px <= 0; py <= 0; o <= 0; layer <= 3;
                        end if;
                    end if;
            end case;
        end if;
    end process;

    img_addr <= std_logic_vector(to_unsigned(a, 17));
    w_addr   <= std_logic_vector(to_unsigned(w, 12));
    mul_a    <= mul_a_r;  mul_b <= mul_b_r;  mul_go <= mul_go_r;
    add_a    <= add_a_r;  add_b <= add_b_r;  add_go <= add_go_r;
    done     <= done_r;
    digit    <= std_logic_vector(to_unsigned(best_o, 4));
end architecture rtl;