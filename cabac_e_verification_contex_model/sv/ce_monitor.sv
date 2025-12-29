class ce_monitor extends uvm_driver;

`uvm_component_utils(ce_monitor)

    virtual ce_if vif;

    integer dump_fd;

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

    function void start_of_simulation_phase(uvm_phase phase);

        dump_fd = $fopen("/home/cc/AliRaza_UVM/cabac_e_verification_contex_model/sv/context_model_rtl_dump.csv", "w");
        
        if (dump_fd == 0)
            `uvm_fatal(get_type_name(), "Failed to open RTL dump file")

        // CSV header (must match C++ exactly)
        $fwrite(dump_fd,"op,qp,init_value,bin,state,mps,entropy_bits,bins_coded\n");

    endfunction


    task run_phase(uvm_phase phase);

        ce_packet pkt;

        string op;

        forever begin 
            
            // @(posedge vif.clk)

            //@(posedge vif.monstart);

            wait(vif.monstart == 1);
            wait(vif.monstart == 0);
            
            //@(posedge vif.clk);
            //#0.0001;
            #1;
            pkt = ce_packet::type_id::create("pkt");
            
            pkt.init = vif.init;
            pkt.qp = vif.qp;
            pkt.init_value = vif.init_value;
            pkt.update = vif.update;
            pkt.bin_val = vif.bin_val;

            // wait(vif.monstart == 0);
            
            //@(posedge vif.clk);
            // #1;
            

            pkt.state = vif.state;
            pkt.mps = vif.mps;
            pkt.entropy_bits = vif.entropy_bits;
            pkt.bins_coded = vif.bins_coded;

            //`uvm_info(get_type_name(), $sformatf("Packet Collected in ce_monitor:\n%s", pkt.sprint()), UVM_HIGH)

            `uvm_info("MONINOR",$sformatf("Output Observe : state = %0d, mps = %0b, entropy_bits = 0x%0h, bins_coded = %0d",pkt.state,pkt.mps,pkt.entropy_bits,pkt.bins_coded),UVM_HIGH)
             
             ce_mon_p.write(pkt);

            // Filter only meaningful transactions
            if (pkt.init || pkt.update) begin

                if (pkt.init)
                    op = "INIT";
                else
                    op = "UPDATE";

                // Dump RTL outputs (MATCH C++ ORDER EXACTLY)
                $fwrite(dump_fd,"%s,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                    op,
                    pkt.qp,
                    pkt.init_value,
                    pkt.bin_val,
                    pkt.state,
                    pkt.mps,
                    pkt.entropy_bits,
                    pkt.bins_coded
                );
            end

            //@(posedge vif.clk);

        end
        
    endtask

    function void final_phase(uvm_phase phase);

        if (dump_fd)
            $fclose(dump_fd);

    endfunction


endclass