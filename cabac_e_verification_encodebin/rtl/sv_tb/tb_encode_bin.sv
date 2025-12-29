`timescale 1ns/1ps

module tb_encode_bin;

  // --------------------------------
  // Clock / Reset
  // --------------------------------
  logic clk;
  logic rst_n;

  always #5 clk = ~clk;   // 100 MHz

  // --------------------------------
  // DUT inputs
  // --------------------------------
  logic        start;
  logic        bin_value;

  logic [6:0]  ctx_state;
  logic        ctx_mps;

  logic [31:0] in_low;
  logic [8:0]  in_range;
  logic [4:0]  in_bitsLeft;
  logic [7:0]  in_bufferedByte;
  logic [7:0]  in_numBufferedBytes;

  // --------------------------------
  // DUT outputs
  // --------------------------------
  logic        done;

  logic        ctx_update_mps;
  logic        ctx_update_lps;

  logic [31:0] out_low;
  logic [8:0]  out_range;
  logic [4:0]  out_bitsLeft;
  logic [7:0]  out_bufferedByte;
  logic [7:0]  out_numBufferedBytes;

  // --------------------------------
  // Writeout interface (unused now)
  // --------------------------------
  logic write_start;
  logic write_done;

  //assign write_done = 1'b0;   // no write-back in current RTL

  // --------------------------------
  // DUT instantiation
  // --------------------------------
  encode_bin dut (
    .clk(clk),
    .rst_n(rst_n),

    .start(start),
    .bin_value(bin_value),
    .done(done),

    .ctx_state(ctx_state),
    .ctx_mps(ctx_mps),
    .ctx_update_mps(ctx_update_mps),
    .ctx_update_lps(ctx_update_lps),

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

  // --------------------------------
  // Test task
  // --------------------------------
  task run_test(
    input logic       bin,
    input logic [6:0] state,
    input logic       mps
  );
    begin
      // Default inputs
      @(negedge clk);
      bin_value           = bin;
      ctx_state           = state;
      ctx_mps             = mps;

      in_low              = 32'd0;
      in_range            = 9'd510;
      in_bitsLeft         = 5'd23;
      in_bufferedByte     = 8'hFF;
      in_numBufferedBytes = 8'd0;

      // 1-cycle start pulse
      @(posedge clk);
      start = 1'b1;
      @(posedge clk);
      #2;
      start = 1'b0;

      wait(write_start ==1'b1);
      @(posedge clk);
      write_done = 1'b1;
      @(posedge clk);
      #2;
      write_done = 1'b0;

      // Wait for completion
      wait (done == 1'b1);
      //@(posedge clk);   // sample after DONE
      #10;
      // Display (matches your C++ log style)
      $display(
        "BIN=%0d  ctx_s=%0d ctx_m=%0d | low=%08x range=%0d bits=%0d ", /*| upd_mps=%0d upd_lps=%0d*/
        bin, state, mps,
        out_low, out_range, out_bitsLeft
        /*ctx_update_mps, ctx_update_lps*/
      );

      // wait for FSM to return to IDLE
      wait (done == 1'b0);
    end
  endtask

  // --------------------------------
  // Stimulus
  // --------------------------------
  initial begin
    clk   = 0;
    rst_n = 0;
    start = 0;

    // Reset
    repeat (5) @(posedge clk);
    rst_n = 1;
    #5;

    $display("------------------------------------------------------------");
    $display("Starting encode_bin RTL test");
    $display("------------------------------------------------------------");

    // Directed tests
    run_test(0, 10, 1);
    run_test(1, 10, 0);
    run_test(0, 20, 1);
    run_test(1, 30, 0);
    run_test(1, 5 , 0);

    $display("------------------------------------------------------------");
    $display("Test completed");
    $display("------------------------------------------------------------");

    $finish;
  end

endmodule