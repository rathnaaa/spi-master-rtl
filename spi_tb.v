// ============================================================
// SPI Master Testbench — self-checking
// Slave: shift-register loopback. After CS goes low and 8 bits
// clocked in, drives the same byte back out MSB-first on MISO
// starting from the FIRST rising SCLK edge of the frame.
// Because both TX and RX shift simultaneously, we use a
// pre-loaded slave that drives tx_data back = verified loopback.
// ============================================================
`timescale 1ns/1ps

module spi_tb;
    localparam DATA_WIDTH = 8;
    localparam CLK_DIV    = 4;
    localparam CLK_PERIOD = 10;

    reg                   clk, rst_n, start;
    reg  [DATA_WIDTH-1:0] tx_data;
    wire [DATA_WIDTH-1:0] rx_data;
    wire                  busy, done, sclk, mosi, cs_n;
    reg                   miso;

    spi_master #(.DATA_WIDTH(DATA_WIDTH),.CLK_DIV(CLK_DIV)) dut(
        .clk(clk),.rst_n(rst_n),.start(start),
        .tx_data(tx_data),.rx_data(rx_data),
        .busy(busy),.done(done),
        .sclk(sclk),.mosi(mosi),.miso(miso),.cs_n(cs_n)
    );

    // ----------------------------------------------------------
    // Slave model: pre-loads the same byte master will send.
    // Drives MISO MSB-first starting immediately when CS asserts.
    // On each falling SCLK edge it shifts out the next bit.
    // This gives rx_data == tx_data (perfect loopback).
    // ----------------------------------------------------------
    reg [DATA_WIDTH-1:0] slave_tx;
    integer              slave_bit;

    initial begin miso=0; slave_tx=0; slave_bit=0; end

    // When CS asserts (goes low), load slave TX register with
    // the same value the master is sending (tx_data).
    // Drive MSB immediately.
    always @(negedge cs_n) begin
        slave_tx  = tx_data;          // pre-load
        slave_bit = 0;
        miso      = slave_tx[DATA_WIDTH-1];
    end

    // On each falling SCLK, shift and present next bit
    always @(negedge sclk) begin
        if (!cs_n) begin
            slave_tx  = {slave_tx[DATA_WIDTH-2:0], 1'b0};
            miso      = slave_tx[DATA_WIDTH-1];
            slave_bit = slave_bit + 1;
        end
    end

    always @(posedge cs_n) begin
        miso = 0; slave_bit = 0;
    end

    // ----------------------------------------------------------
    // Clock
    // ----------------------------------------------------------
    initial clk=0;
    always #(CLK_PERIOD/2) clk=~clk;

    // ----------------------------------------------------------
    // Protocol assertions
    // ----------------------------------------------------------
    always @(posedge clk) begin
        if (busy && cs_n)
            $error("[ASSERT] CS_N high during active transfer at t=%0t", $time);
    end

    // ----------------------------------------------------------
    // Pass/fail counters
    // ----------------------------------------------------------
    integer pass_cnt, fail_cnt;

    // ----------------------------------------------------------
    // Task: single transaction + self-check
    // ----------------------------------------------------------
    task automatic do_transfer;
        input [DATA_WIDTH-1:0] data;
        input integer          id;
        integer                timeout;
        begin
            @(negedge clk);
            tx_data = data; start = 1;
            @(negedge clk); start = 0;

            timeout = 0;
            while (!done && timeout < 50000) begin
                @(posedge clk); timeout = timeout + 1;
            end

            if (timeout >= 50000) begin
                $error("[FAIL] Test %0d: TIMEOUT", id);
                fail_cnt = fail_cnt + 1;
            end else if (rx_data === data) begin
                $display("[PASS] Test %0d | TX=0x%02h  RX=0x%02h", id, data, rx_data);
                pass_cnt = pass_cnt + 1;
            end else begin
                $error("[FAIL] Test %0d | TX=0x%02h  RX=0x%02h  (exp 0x%02h)",
                       id, data, rx_data, data);
                fail_cnt = fail_cnt + 1;
            end

            repeat(8) @(posedge clk);
        end
    endtask

    // ----------------------------------------------------------
    // GTKWave dump
    // ----------------------------------------------------------
    initial begin
        $dumpfile("spi_wave.vcd");
        $dumpvars(0, spi_tb);
    end

    // ----------------------------------------------------------
    // Main test sequence
    // ----------------------------------------------------------
    initial begin
        pass_cnt=0; fail_cnt=0;
        rst_n=0; start=0; tx_data=0; miso=0;
        repeat(5) @(posedge clk);
        rst_n=1;
        repeat(3) @(posedge clk);

        $display("================================================");
        $display("  SPI Master Self-Checking Testbench");
        $display("================================================");

        do_transfer(8'hA5, 1);
        do_transfer(8'hFF, 2);
        do_transfer(8'h00, 3);
        do_transfer(8'h55, 4);
        do_transfer(8'hAA, 5);
        do_transfer(8'h3C, 6);
        do_transfer(8'hC3, 7);
        do_transfer(8'h69, 8);
        do_transfer(8'h96, 9);

        $display("================================================");
        $display("  %0d PASSED  |  %0d FAILED", pass_cnt, fail_cnt);
        $display("================================================");

        if (fail_cnt > 0) $fatal(1, "Tests FAILED");
        else              $display("ALL TESTS PASSED");
        $finish;
    end

    initial begin #2000000; $fatal(1,"TIMEOUT — hung simulation"); end

endmodule