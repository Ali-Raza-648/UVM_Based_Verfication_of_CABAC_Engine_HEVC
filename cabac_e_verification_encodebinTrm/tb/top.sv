module top();

    import uvm_pkg::*;
    
    `include "uvm_macros.svh"

    import ce_pkg::*;

    `include "testbench.sv"

    `include "testbench_lib.sv"


    bit clk = 0;
    bit rst = 1;

    //logic sck_o,ss_o,mosi_o;

    always #5 clk = ~clk;

    ce_if ce_if_inst(clk,rst);
    
    encode_bin_trm_core dut (
        .clk(ce_if_inst.clk),
        .rst_n(ce_if_inst.rst_n),
        .start(ce_if_inst.start),
        .bin_value(ce_if_inst.bin_value),
        .done(ce_if_inst.done),
        .binCountInc(ce_if_inst.binCountInc),
        .binsCoded(ce_if_inst.binsCoded),
        .in_low(ce_if_inst.in_low),
        .in_range(ce_if_inst.in_range),
        .in_bitsLeft(ce_if_inst.in_bitsLeft),
        .in_bufferedByte(ce_if_inst.in_bufferedByte),
        .in_numBufferedBytes(ce_if_inst.in_numBufferedBytes),
        .out_low(ce_if_inst.out_low),
        .out_range(ce_if_inst.out_range),
        .out_bitsLeft(ce_if_inst.out_bitsLeft),
        .out_bufferedByte(ce_if_inst.out_bufferedByte),
        .out_numBufferedBytes(ce_if_inst.out_numBufferedBytes),
        .write_start(ce_if_inst.write_start),
        .write_done(ce_if_inst.write_done)
    );

    trm_env_model env_model (
    .clk   (ce_if_inst.clk),
    .rst_n (ce_if_inst.rst_n),

    // TB control
    .start_i        (ce_if_inst.start),
    .bin_value_i   (ce_if_inst.bin_value),
    .binCountInc_i (ce_if_inst.binCountInc),

    // Observe DUT outputs
    .dut_out_low              (ce_if_inst.out_low),
    .dut_out_range            (ce_if_inst.out_range),
    .dut_out_bitsLeft         (ce_if_inst.out_bitsLeft),
    .dut_out_bufferedByte     (ce_if_inst.out_bufferedByte),
    .dut_out_numBufferedBytes (ce_if_inst.out_numBufferedBytes),
    .dut_write_start          (ce_if_inst.write_start),

    // Drive DUT inputs
    .dut_in_low              (ce_if_inst.in_low),
    .dut_in_range            (ce_if_inst.in_range),
    .dut_in_bitsLeft         (ce_if_inst.in_bitsLeft),
    .dut_in_bufferedByte     (ce_if_inst.in_bufferedByte),
    .dut_in_numBufferedBytes (ce_if_inst.in_numBufferedBytes),
    .dut_write_done          (ce_if_inst.write_done)
    );


    initial begin

        uvm_config_db#(virtual ce_if)::set(null, "*.tb.agent.*", "ce_vif", ce_if_inst);

        run_test();
    
    end

    initial begin 

         rst = 0;
         #20; 
         rst = 1;
    end
    
endmodule