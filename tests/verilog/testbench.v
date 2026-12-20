`timescale 1ns/1ps

module testbench;

    reg clk = 0;
    reg reset = 0;
    reg start = 0;
    reg enable = 1;
    reg [7:0] n = 0;

    wire [14:0] sum;
    wire done;

    integer passed = 0;
    integer failed = 0;
    integer cycles;
    reg [14:0] saved_sum;
    reg [7:0] saved_counter;

    running_sum dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .enable(enable),
        .n(n),
        .sum(sum),
        .done(done)
    );

    always #5 clk = ~clk;

    task reset_system;
        begin
            @(negedge clk);
            reset = 1;
            start = 0;
            @(negedge clk);
            reset = 0;
        end
    endtask

    task start_test(input [7:0] value);
        begin
            @(negedge clk);
            n = value;
            start = 1;
            @(negedge clk);
            start = 0;
        end
    endtask

    task check_result(
        input integer test_id,
        input [14:0] expected
    );
        begin
            cycles = 0;

            while (!done && cycles < 300) begin
                @(negedge clk);
                cycles = cycles + 1;
            end

            if (done === 1'b1 && sum === expected) begin
                passed = passed + 1;
                $display(
                    "TEST %0d PASS: SUM=%0d EXPECTED=%0d",
                    test_id, sum, expected
                );
            end else begin
                failed = failed + 1;
                $display(
                    "TEST %0d FAIL: SUM=%0d EXPECTED=%0d",
                    test_id, sum, expected
                );
            end
        end
    endtask

    initial begin

        $dumpfile("results/verilog_waveform.vcd");
        $dumpvars(0, testbench);

        reset_system;

        // Test 1: N = 0
        start_test(0);
        check_result(1, 0);

        // Test 2: N = 5
        start_test(5);
        check_result(2, 10);

        // Test 3: N = 10
        start_test(10);
        check_result(3, 45);

        // Test 4: N = 255
        start_test(255);
        check_result(4, 32385);

        // Test 5: ENABLE pause and resume
        start_test(10);
        repeat (3) @(negedge clk);

        enable = 0;
        saved_sum = sum;
        saved_counter = dut.counter;

        repeat (5) @(negedge clk);

        if (sum !== saved_sum ||
            dut.counter !== saved_counter ||
            done !== 1'b0) begin
            $display("TEST 5 FAIL: Pause");
            failed = failed + 1;
            enable = 1;
            reset_system;
        end else begin
            enable = 1;
            check_result(5, 45);
        end

        // Test 6: RESET during calculation
        start_test(20);
        repeat (4) @(negedge clk);
        reset_system;

        if (sum === 0 &&
            done === 0 &&
            dut.counter === 0 &&
            dut.state === 2'b00) begin
            passed = passed + 1;
            $display("TEST 6 PASS: RESET");
        end else begin
            failed = failed + 1;
            $display("TEST 6 FAIL: RESET");
        end

        // Test 7: Restart after completion
        start_test(5);
        cycles = 0;
        while (!done && cycles < 300) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (done !== 1'b1 || sum !== 15'd10) begin
            failed = failed + 1;
            $display("TEST 7 FAIL: Initial run");
            reset_system;
        end else begin
            start_test(10);
            check_result(7, 45);
        end

        // Test 8: Change N during calculation
        start_test(10);
        repeat (3) @(negedge clk);
        n = 20;
        check_result(8, 45);

        $display("----------------------------");
        $display("PASSED: %0d", passed);
        $display("FAILED: %0d", failed);
        $display("----------------------------");

        if (failed != 0)
            $fatal(1, "Verification failed");

        $finish;
    end

endmodule
