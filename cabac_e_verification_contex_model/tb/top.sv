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

    // DUT instantiation

    context_model_top dut(.clk(ce_if_inst.clk),.rst_n(ce_if_inst.rst_n),.init(ce_if_inst.init),.qp(ce_if_inst.qp),.init_value(ce_if_inst.init_value),  
                          .update(ce_if_inst.update),.bin_val(ce_if_inst.bin_val),.state(ce_if_inst.state),.mps(ce_if_inst.mps),.entropy_bits(ce_if_inst.entropy_bits),.bins_coded(ce_if_inst.bins_coded));  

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