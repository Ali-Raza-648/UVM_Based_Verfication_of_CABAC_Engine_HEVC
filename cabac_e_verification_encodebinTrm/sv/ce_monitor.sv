class ce_monitor extends uvm_monitor;

    `uvm_component_utils(ce_monitor)

    virtual ce_if vif;

    integer dump_fd;

    uvm_analysis_port #(ce_packet) ce_mon_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        ce_mon_ap = new("ce_mon_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ce_if)::get(this, "", "ce_vif", vif))
            `uvm_fatal("NOVIF", "ce_if interface not set in ce_monitor!")
    endfunction

    function void start_of_simulation_phase(uvm_phase phase);

        dump_fd = $fopen("/home/cc/AliRaza_UVM/cabac_e_verification_encodebinTrm/sv/encodebinTrm_rtl_dump.csv", "w");
        
        if (dump_fd == 0)
            `uvm_fatal(get_type_name(), "Failed to open RTL dump file")

        // CSV header (must match C++ exactly)
        $fwrite(dump_fd,"BIN,low,range,bitsLeft,bufferedByte,numBufferedBytes,binsCoded\n");

    endfunction

    task run_phase(uvm_phase phase);
        ce_packet pkt;

        forever begin
            // Wait for start pulse
            @(posedge vif.clk iff vif.start);

            pkt = ce_packet::type_id::create("pkt");

            // Capture INPUTS (BEFORE)
            pkt.bin_value           = vif.bin_value;
            pkt.in_low              = vif.in_low;
            pkt.in_range            = vif.in_range;
            pkt.in_bitsLeft         = vif.in_bitsLeft;
            pkt.in_bufferedByte     = vif.in_bufferedByte;
            pkt.in_numBufferedBytes = vif.in_numBufferedBytes;

            // Wait for DONE pulse
            @(posedge vif.clk iff vif.done);
            //#5;
            // Capture OUTPUTS (AFTER)
            pkt.out_low              = vif.out_low;
            pkt.out_range            = vif.out_range;
            pkt.out_bitsLeft         = vif.out_bitsLeft;
            pkt.out_bufferedByte     = vif.out_bufferedByte;
            pkt.out_numBufferedBytes = vif.out_numBufferedBytes;
            pkt.binsCoded            = vif.binsCoded;

            // EXACT RTL TB PRINT
            //#50ns;
            $display(
                "BIN=%0d | low=%0d range=%0d bitsLeft=%0d bufferedByte=%0d numBufferedBytes=%0d binsCoded=%0d",
                pkt.bin_value,
                pkt.out_low,
                pkt.out_range,
                pkt.out_bitsLeft,
                pkt.out_bufferedByte,
                pkt.out_numBufferedBytes,
                pkt.binsCoded
            );

            $fwrite(dump_fd,"%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                pkt.bin_value,
                pkt.out_low,
                pkt.out_range,
                pkt.out_bitsLeft,
                pkt.out_bufferedByte,
                pkt.out_numBufferedBytes,
                pkt.binsCoded
            );

            ce_mon_ap.write(pkt);
        end
    endtask

    function void final_phase(uvm_phase phase);

        if (dump_fd)
            $fclose(dump_fd);

    endfunction


endclass

// class ce_monitor extends uvm_driver;

// `uvm_component_utils(ce_monitor)

//     virtual ce_if vif;

//     uvm_analysis_port #(ce_packet) ce_mon_p;

//     function new(string name, uvm_component parent);
//         super.new(name,parent);
//         ce_mon_p = new("ce_mon_p",this);
//     endfunction

//     function void build_phase (uvm_phase phase);
//         super.build_phase(phase);
//         if(!uvm_config_db#(virtual ce_if)::get(this,"", "ce_vif", vif))
//             `uvm_fatal("NOVIF", "ce_if interface not set as observed in ce_monitor!")
//     endfunction

//     task run_phase(uvm_phase phase);

//         ce_packet pkt;

//         forever begin 

//             //@(posedge vif.clk)

//             //@(posedge vif.monstart);
//             wait(vif.monstart == 1'b1);
//             wait(vif.monstart == 1'b0);
//             //wait(vif.done);
//             @(negedge vif.clk);
            
//             //#1;

//             pkt = ce_packet::type_id::create("pkt");
            
//             pkt.start = vif.start;
//             pkt.bin_value = vif.bin_value;
//             pkt.binCountInc = vif.binCountInc;
//             pkt.in_low = vif.in_low;
//             pkt.in_range = vif.in_range;
//             pkt.in_bitsLeft = vif.in_bitsLeft;
//             pkt.in_bufferedByte = vif.in_bufferedByte;
//             pkt.in_numBufferedBytes = vif.in_numBufferedBytes;
//             pkt.write_done = vif.write_done;
//             pkt.write_low_out = vif.write_low_out;
//             pkt.write_bitsLeft_out = vif.write_bitsLeft_out;
//             pkt.write_bufferedByte_out = vif.write_bufferedByte_out;
//             pkt.write_numBufferedBytes_out = vif.write_numBufferedBytes_out;

//             //wait(vif.done == 1'b1);
//             @(negedge vif.clk);

//             pkt.done = vif.done;

//             pkt.binsCoded = vif.binsCoded; 

//             pkt.out_low = vif.out_low;
//             pkt.out_range = vif.out_range;
//             pkt.out_bitsLeft = vif.out_bitsLeft;
//             pkt.out_bufferedByte = vif.out_bufferedByte;
//             pkt.out_numBufferedBytes = vif.out_numBufferedBytes;

//             pkt.write_start = vif.write_start;
            


//             //`uvm_info(get_type_name(), $sformatf("Packet Collected in ce_monitor:\n%s", pkt.sprint()), UVM_HIGH)

//             `uvm_info("MONINOR",$sformatf("Output Observe : bin = %0d, low = %0d range = %0d, bitsLeft = %0d, bufferedByte = %0d, numBufferedBytes = %0d , binsCoded = %0d",pkt.bin_value,pkt.out_low,pkt.out_range,pkt.out_bitsLeft,pkt.out_bufferedByte,pkt.out_numBufferedBytes,pkt.binsCoded),UVM_MEDIUM)
             
//              ce_mon_p.write(pkt);

//             //@(posedge vif.clk);

//         end
        
//     endtask

// endclass