class testbench_lib extends uvm_test;

`uvm_component_utils(testbench_lib)

    testbench tb;

    // SEQUENCE HANDLE

    ce_encode_bin_trm_seq sq3;

    function new(string name, uvm_component parent = null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        
        super.build_phase(phase);

        tb = testbench::type_id::create("tb",this);

    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
    
        uvm_top.print_topology();
    
    endfunction

   task run_phase(uvm_phase phase);

    phase.raise_objection(this);

    sq3 = ce_encode_bin_trm_seq::type_id::create("sq3");
    sq3.start(tb.agent.c_seqr);

    // Allow DUT + monitor to finish last transaction
    #200ns;

    phase.drop_objection(this);
    
endtask

endclass