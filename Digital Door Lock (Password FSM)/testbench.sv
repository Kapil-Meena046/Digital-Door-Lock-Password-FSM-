// Code your testbench here
// or browse Examples
`timescale 1ns/1ps

module tb_door_lock;

    reg clk;
    reg rst;
    reg key_bit;
    reg key_valid;

    wire unlock;

    integer pass_count;
    integer fail_count;

    door_lock uut (
        .clk(clk),
        .rst(rst),
        .key_bit(key_bit),
        .key_valid(key_valid),
        .unlock(unlock)
    );

    // Generate clock with 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // Task to enter one password bit
    task enter_bit;
        input bit_value;
        begin
            @(negedge clk);
            key_bit = bit_value;
            key_valid = 1;

            @(negedge clk);
            key_valid = 0;
            key_bit = 0;
        end
    endtask

    // Task to check lock output
    task check_result;
        input expected;
        begin
            if (unlock === expected) begin
                $display("PASS: UNLOCK=%b EXPECTED=%b",
                         unlock, expected);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: UNLOCK=%b EXPECTED=%b",
                         unlock, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("door_lock.vcd");
        $dumpvars(0, tb_door_lock);

        pass_count = 0;
        fail_count = 0;

        rst = 1;
        key_bit = 0;
        key_valid = 0;

        repeat(2) @(negedge clk);
        rst = 0;

        $display("------------------------------");
        $display("DIGITAL DOOR LOCK SIMULATION");
        $display("PASSWORD = 1011");
        $display("------------------------------");

        // Test incorrect password: 1001
        enter_bit(1);
        enter_bit(0);
        enter_bit(0);
        enter_bit(1);

        check_result(0);

        // Reset before entering correct password
        @(negedge clk);
        rst = 1;

        @(negedge clk);
        rst = 0;

        // Test correct password: 1011
        enter_bit(1);
        enter_bit(0);
        enter_bit(1);
        enter_bit(1);

        check_result(1);

        // Verify that the door remains unlocked
        check_result(1);

        $display("------------------------------");
        $display("SIMULATION SUMMARY");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("------------------------------");

        $finish;
    end

    initial begin
        #10000;
        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule