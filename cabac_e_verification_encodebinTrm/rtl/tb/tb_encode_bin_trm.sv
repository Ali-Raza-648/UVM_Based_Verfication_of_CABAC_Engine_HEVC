`timescale 1ns/1ps

module tb_encode_bin_trm;

  // --------------------------------------------
  // Clock / Reset
  // --------------------------------------------
  logic clk;
  logic rst_n;

  always #5 clk = ~clk;   // 100 MHz

  // --------------------------------------------
  // DUT I/O
  // --------------------------------------------
  logic        start;
  logic        bin_value;
  logic        done;

  logic [31:0] binCountInc;
  logic [31:0] binsCoded;

  logic [31:0] in_low;
  logic [8:0]  in_range;
  logic [4:0]  in_bitsLeft;
  logic [7:0]  in_bufferedByte;
  logic [7:0]  in_numBufferedBytes;

  logic [31:0] out_low;
  logic [8:0]  out_range;
  logic [4:0]  out_bitsLeft;
  logic [7:0]  out_bufferedByte;
  logic [7:0]  out_numBufferedBytes;

  logic        write_start;
  logic        write_done;

  // --------------------------------------------
  // DUT
  // --------------------------------------------
  encode_bin_trm_core dut (
    .clk(clk),
    .rst_n(rst_n),

    .start(start),
    .bin_value(bin_value),
    .done(done),

    .binCountInc(binCountInc),
    .binsCoded(binsCoded),

    .in_low(in_low),
    .in_range(in_range),
    .in_bitsLeft(in_bitsLeft),
    .in_bufferedByte(in_bufferedByte),
    .in_numBufferedBytes(in_numBufferedBytes),

    .out_low(out_low),
    .out_range(out_range),
    .out_bitsLeft(out_bitsLeft),
    .out_bufferedByte(out_bufferedByte),
    .out_numBufferedBytes(out_numBufferedBytes),

    .write_start(write_start),
    .write_done(write_done)
  );

  // --------------------------------------------
  // Dummy writeout model (1-cycle acknowledge)
  // --------------------------------------------
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      write_done <= 1'b0;
    else begin
      write_done <= write_start;  // acknowledge next cycle
    end
  end

  // --------------------------------------------
  // Pretty dump (C++ style)
  // --------------------------------------------
  task dump_state(string tag);
    $display(
      "%s | BIN=%0d | low=%0d range=%0d bitsLeft=%0d bufferedByte=%0d numBufferedBytes=%0d binsCoded=%0d",
      tag,
      bin_value,
      out_low,
      out_range,
      out_bitsLeft,
      out_bufferedByte,
      out_numBufferedBytes,
      binsCoded
    );
  endtask

  // --------------------------------------------
  // Stimulus
  // --------------------------------------------
  int bin_seq [0:2] = '{0, 1, 0};

  initial begin
    // Init
    clk   = 0;
    rst_n = 0;
    start = 0;

    bin_value   = 0;
    binCountInc = 1;

    // Initial CABAC state (match C++ TB)
    in_low              = 32'd0;
    in_range            = 9'd510;
    in_bitsLeft         = 5'd23;
    in_bufferedByte     = 8'hFF;
    in_numBufferedBytes = 8'd0;

    // Reset
    repeat (5) @(posedge clk);
    rst_n = 1;

    $display("--------------------------------------------");
    $display("Starting encode_bin_trm_core RTL Test");
    $display("--------------------------------------------");

    foreach (bin_seq[i]) begin
      bin_value = bin_seq[i];

      // BEFORE snapshot
      @(posedge clk);
      //dump_state("BEFORE");

      // 1-cycle start pulse
      start = 1'b1;
      @(posedge clk);
      start = 1'b0;

      // Wait for completion
      wait (done == 1'b1);
      @(posedge clk);

      // AFTER snapshot
      dump_state("AFTER ");

      $display("--------------------------------------------");

      // Feed back outputs as next inputs
      in_low              = out_low;
      in_range            = out_range;
      in_bitsLeft         = out_bitsLeft;
      in_bufferedByte     = out_bufferedByte;
      in_numBufferedBytes = out_numBufferedBytes;
    end

    $display("Test completed");
    $finish;
  end

endmodule