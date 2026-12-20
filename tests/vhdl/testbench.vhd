library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.ENV.ALL;

entity testbench is
end entity;

architecture SIM of testbench is

    signal clk    : std_logic := '0';
    signal reset  : std_logic := '0';
    signal start  : std_logic := '0';
    signal enable : std_logic := '1';
    signal n      : std_logic_vector(7 downto 0) := (others => '0');
    signal sum    : std_logic_vector(14 downto 0);
    signal done   : std_logic;

begin

    clk <= not clk after 5 ns;

    dut: entity work.running_sum
        port map (
            clk    => clk,
            reset  => reset,
            start  => start,
            enable => enable,
            n      => n,
            sum    => sum,
            done   => done
        );

    stimulus: process

        variable passed : integer := 0;
        variable failed : integer := 0;
        variable saved_sum : std_logic_vector(14 downto 0);

        procedure reset_system is
        begin
            wait until falling_edge(clk);
            reset <= '1';
            start <= '0';
            wait until falling_edge(clk);
            reset <= '0';
        end procedure;

        procedure start_test(value : natural) is
        begin
            wait until falling_edge(clk);
            n <= std_logic_vector(to_unsigned(value, 8));
            start <= '1';
            wait until falling_edge(clk);
            start <= '0';
        end procedure;

        procedure verify(
            test_id : natural;
            condition : boolean
        ) is
        begin
            if condition then
                passed := passed + 1;
                report "TEST " & integer'image(test_id) & " PASS";
            else
                failed := failed + 1;
                report "TEST " & integer'image(test_id) & " FAIL"
                    severity warning;
            end if;
        end procedure;

        procedure check_result(
            test_id : natural;
            expected : natural
        ) is
        begin
            for i in 1 to 300 loop
                exit when done = '1';
                wait until falling_edge(clk);
            end loop;

            verify(
                test_id,
                done = '1' and
                unsigned(sum) = expected
            );

            report "SUM=" &
                integer'image(to_integer(unsigned(sum))) &
                " EXPECTED=" & integer'image(expected);
        end procedure;

    begin

        reset_system;

        -- TEST 1: N = 0
        start_test(0);
        check_result(1, 0);

        -- TEST 2: N = 5
        start_test(5);
        check_result(2, 10);

        -- TEST 3: N = 10
        start_test(10);
        check_result(3, 45);

        -- TEST 4: N = 255
        start_test(255);
        check_result(4, 32385);

        -- TEST 5: Pause and resume
        start_test(10);

        for i in 1 to 3 loop
            wait until falling_edge(clk);
        end loop;

        enable <= '0';
        saved_sum := sum;

        for i in 1 to 5 loop
            wait until falling_edge(clk);
        end loop;

        if sum /= saved_sum or done /= '0' then
            verify(5, false);
            enable <= '1';
            reset_system;
        else
            enable <= '1';
            check_result(5, 45);
        end if;

        -- TEST 6: RESET during calculation
        start_test(20);

        for i in 1 to 4 loop
            wait until falling_edge(clk);
        end loop;

        reset_system;

        verify(
            6,
            unsigned(sum) = 0 and done = '0'
        );

        -- TEST 7: Restart after completion
        start_test(5);

        for i in 1 to 300 loop
            exit when done = '1';
            wait until falling_edge(clk);
        end loop;

        if done = '1' and unsigned(sum) = 10 then
            start_test(10);
            check_result(7, 45);
        else
            verify(7, false);
            reset_system;
        end if;

        -- TEST 8: Change N during calculation
        start_test(10);

        for i in 1 to 3 loop
            wait until falling_edge(clk);
        end loop;

        n <= std_logic_vector(to_unsigned(20, 8));
        check_result(8, 45);

        report "----------------------------";
        report "PASSED: " & integer'image(passed);
        report "FAILED: " & integer'image(failed);
        report "----------------------------";

        assert failed = 0
            report "Verification failed"
            severity failure;

        finish;
        wait;

    end process;

end architecture;
