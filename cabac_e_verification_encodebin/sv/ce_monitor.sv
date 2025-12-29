class ce_monitor extends uvm_driver;

`uvm_component_utils(ce_monitor)

    virtual ce_if vif;

    uvm_analysis_port #(ce_packet) ce_mon_p;

    function new(string name, uvm_component parent);
        super.new(name,parent);
        ce_mon_p = new("ce_mon_p",this);
    endfunction

    function void build_phase (uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ce_if)::get(this,"", "ce_vif", vif))
            `uvm_fatal("NOVIF", "ce_if interface not set as observed in ce_monitor!")
    endfunction

    task run_phase(uvm_phase phase);

        ce_packet pkt;

        forever begin 

            //@(posedge vif.clk)

            //@(posedge vif.monstart);
            wait(vif.monstart == 1);
            wait(vif.monstart == 0);

            #1;

            pkt = ce_packet::type_id::create("pkt");
            
            pkt.start = vif.start;
            pkt.bin_value = vif.bin_value;
            pkt.ctx_state = vif.ctx_state;
            pkt.ctx_mps = vif.ctx_mps;
            pkt.in_low = vif.in_low;
            pkt.in_range = vif.in_range;
            pkt.in_bitsLeft = vif.in_bitsLeft;
            pkt.in_bufferedByte = vif.in_bufferedByte;
            pkt.in_numBufferedBytes = vif.in_numBufferedBytes;
            pkt.write_done = vif.write_done;
            // pkt.write_low_out = vif.write_low_out;
            // pkt.write_bitsLeft_out = vif.write_bitsLeft_out;
            // pkt.write_bufferedByte_out = vif.write_bufferedByte_out;
            // pkt.write_numBufferedBytes_out = vif.write_numBufferedBytes_out;

            //@(posedge vif.clk);

            pkt.done = vif.done;

            pkt.ctx_update_mps = vif.ctx_update_mps; 
            pkt.ctx_update_lps = vif.ctx_update_lps;  

            pkt.out_low = vif.out_low;
            pkt.out_range = vif.out_range;
            pkt.out_bitsLeft = vif.out_bitsLeft;
            pkt.out_bufferedByte = vif.out_bufferedByte;
            pkt.out_numBufferedBytes = vif.out_numBufferedBytes;

            pkt.write_start = vif.write_start;
            


            `uvm_info(get_type_name(), $sformatf("Packet Collected in ce_monitor:\n%s", pkt.sprint()), UVM_HIGH)

            `uvm_info("MONINOR",$sformatf("Output Observe : done = %0d, ctx_update_mps = %0d, ctx_update_lps = %0d, out_low = %0d \n out_range = %0d, out_bitsLeft = %0d, out_bufferedByte = %0d, out_numBufferedBytes = %0d ",vif.done,vif.ctx_update_mps,vif.ctx_update_lps,vif.out_low,vif.out_range,vif.out_bitsLeft,vif.out_bufferedByte,vif.out_numBufferedBytes),UVM_MEDIUM)
             
             ce_mon_p.write(pkt);

            //@(posedge vif.clk);

        end
        
    endtask

endclass