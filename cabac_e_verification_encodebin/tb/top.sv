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

    encode_bin dut(
        .clk(ce_if_inst.clk),
        .rst_n(ce_if_inst.rst_n),
        .start(ce_if_inst.start),
        .bin_value(ce_if_inst.bin_value),
        .ctx_state(ce_if_inst.ctx_state),
        .ctx_mps(ce_if_inst.ctx_mps),
        .in_low(ce_if_inst.in_low),
        .in_range(ce_if_inst.in_range),
        .in_bitsLeft(ce_if_inst.in_bitsLeft),
        .in_bufferedByte(ce_if_inst.in_bufferedByte),
        .in_numBufferedBytes(ce_if_inst.in_numBufferedBytes),
        .write_done(ce_if_inst.write_done),
        // .write_low_out(ce_if_inst.write_low_out),
        // .write_bitsLeft_out(ce_if_inst.write_bitsLeft_out),
        // .write_bufferedByte_out(ce_if_inst.write_bufferedByte_out),
        // .write_numBufferedBytes_out(ce_if_inst.write_numBufferedBytes_out),
        .done(ce_if_inst.done),
        .ctx_update_mps(ce_if_inst.ctx_update_mps),
        .ctx_update_lps(ce_if_inst.ctx_update_lps),
        .out_low(ce_if_inst.out_low),
        .out_range(ce_if_inst.out_range),
        .out_bitsLeft(ce_if_inst.out_bitsLeft),
        .out_bufferedByte(ce_if_inst.out_bufferedByte),
        .out_numBufferedBytes(ce_if_inst.out_numBufferedBytes),
        .write_start(ce_if_inst.write_start)
    );

    initial begin

        uvm_config_db#(virtual ce_if)::set(null, "*.tb.agent.*", "ce_vif", ce_if_inst);

        run_test();
    
    end

    initial begin 

         #2 rst = 0;
         #4; 
         rst = 1;
    end
    
endmodule