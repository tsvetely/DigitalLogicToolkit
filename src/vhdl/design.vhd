library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity running_sum is
    port (
        clk    : in  std_logic;
        reset  : in  std_logic;
        start  : in  std_logic;
        enable : in  std_logic;
        n      : in  std_logic_vector(7 downto 0);
        sum    : out std_logic_vector(14 downto 0);
        done   : out std_logic
    );
end entity;

architecture RTL of running_sum is

    type state_type is (IDLE, RUNNING, FINISHED);

    signal state   : state_type;
    signal counter : unsigned(7 downto 0);
    signal n_reg   : unsigned(7 downto 0);
    signal sum_reg : unsigned(14 downto 0);

begin

    sum <= std_logic_vector(sum_reg);
    done <= '1' when state = FINISHED else '0';

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state   <= IDLE;
                counter <= (others => '0');
                n_reg   <= (others => '0');
                sum_reg <= (others => '0');
            else
                case state is

                    when IDLE | FINISHED =>
                        if start = '1' then
                            n_reg <= unsigned(n);
                            counter <= (others => '0');
                            sum_reg <= (others => '0');

                            if unsigned(n) = 0 then
                                state <= FINISHED;
                            else
                                state <= RUNNING;
                            end if;
                        end if;

                    when RUNNING =>
                        if enable = '1' then
                            sum_reg <= sum_reg +
                                resize(counter, sum_reg'length);

                            counter <= counter + 1;

                            if counter = n_reg - 1 then
                                state <= FINISHED;
                            end if;
                        end if;

                end case;
            end if;
        end if;
    end process;

end architecture;
