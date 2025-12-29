class ce_driver extends uvm_driver #(ce_packet);

`uvm_component_utils(ce_driver)

    virtual ce_if vif;

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase (uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ce_if)::get(this,"", "ce_vif", vif))
            `uvm_fatal("NOVIF", "ce_if interface not set as observed in ce_driver!")
    endfunction

    task run_phase(uvm_phase phase);

        ce_packet pkt;

        forever begin

            seq_item_port.get_next_item(pkt);

            #1;

            //`uvm_info(get_type_name(), $sformatf("Sending Packet FROM ce_driver:\n%s", pkt.sprint()), UVM_HIGH)

            drive_to_dut(pkt); 


            seq_item_port.item_done();

        end
        
    endtask

    task drive_to_dut(ce_packet dpkt);
       
       @(negedge vif.clk)

       vif.monstart = 1'b1;
       
       vif.init = dpkt.init;
       vif.qp = dpkt.qp;
       vif.init_value = dpkt.init_value;
       vif.update = dpkt.update;
       vif.bin_val = dpkt.bin_val;

       @(posedge vif.clk)

       vif.monstart = 1'b0;
        
    endtask

endclass