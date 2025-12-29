class ce_driver extends uvm_driver #(ce_packet);
    `uvm_component_utils(ce_driver)

    virtual ce_if vif;

    // CABAC state registers (FEEDBACK STATE)
    logic [31:0] curr_low;
    logic [8:0]  curr_range;
    logic [4:0]  curr_bitsLeft;
    logic [7:0]  curr_bufferedByte;
    logic [7:0]  curr_numBufferedBytes;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        if(!uvm_config_db#(virtual ce_if)::get(this,"","ce_vif",vif))
            `uvm_fatal("NOVIF","ce_if not set")
    endfunction

    task run_phase(uvm_phase phase);
        ce_packet pkt;

        wait (vif.rst_n == 1);
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(pkt);

            @(negedge vif.clk);
            vif.start       = pkt.start;
            vif.bin_value   = pkt.bin_value;
            vif.binCountInc = pkt.binCountInc;

            @(negedge vif.clk);
            #30;
            vif.start = 0;

            //wait (vif.done == 1);

            seq_item_port.item_done();
        end
    endtask


    // task drive(ce_packet p);
        
    //     @(negedge vif.clk);

    //     vif.start              = p.start;
    //     vif.bin_value          = p.bin_value;
    //     vif.binCountInc        = p.binCountInc;
    //     vif.in_low             = p.in_low;
    //     vif.in_range           = p.in_range;
    //     vif.in_bitsLeft        = p.in_bitsLeft;
    //     vif.in_bufferedByte    = p.in_bufferedByte;
    //     vif.in_numBufferedBytes= p.in_numBufferedBytes;

    //     @(negedge vif.clk);
    //     #10;
    //     vif.start = 0;
    // endtask

endclass



// class ce_driver extends uvm_driver #(ce_packet);

// `uvm_component_utils(ce_driver)

//     virtual ce_if vif;

//     function new(string name, uvm_component parent);
//         super.new(name,parent);
//     endfunction

//     function void build_phase (uvm_phase phase);
//         super.build_phase(phase);
//         if(!uvm_config_db#(virtual ce_if)::get(this,"", "ce_vif", vif))
//             `uvm_fatal("NOVIF", "ce_if interface not set as observed in ce_driver!")
//     endfunction

//     task run_phase(uvm_phase phase);

//         ce_packet pkt;

//         forever begin

//             seq_item_port.get_next_item(pkt);
            
//             #1;

//             //`uvm_info(get_type_name(), $sformatf("Sending Packet FROM ce_driver:\n%s", pkt.sprint()), UVM_HIGH)

//             drive_to_dut(pkt); 


//             seq_item_port.item_done();

//         end
        
//     endtask

//     task drive_to_dut(ce_packet dpkt);

//         @(negedge vif.clk)

//         vif.monstart = 1'b1;
       
//         vif.start = dpkt.start;
//         vif.bin_value = dpkt.bin_value;
//         vif.binCountInc = dpkt.binCountInc;
//         vif.in_low = dpkt.in_low;
//         vif.in_range = dpkt.in_range;
//         vif.in_bitsLeft = dpkt.in_bitsLeft;
//         vif.in_bufferedByte = dpkt.in_bufferedByte;
//         vif.in_numBufferedBytes = dpkt.in_numBufferedBytes;
//         vif.write_done = dpkt.write_done;
//         vif.write_low_out = dpkt.write_low_out;
//         vif.write_bitsLeft_out = dpkt.write_bitsLeft_out;
//         vif.write_bufferedByte_out = dpkt.write_bufferedByte_out;
//         vif.write_numBufferedBytes_out = dpkt.write_numBufferedBytes_out;

//        @(posedge vif.clk)

//        vif.monstart = 1'b0;
        
//     endtask

// endclass