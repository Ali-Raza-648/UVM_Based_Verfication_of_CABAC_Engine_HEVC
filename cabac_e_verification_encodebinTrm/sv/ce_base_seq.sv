class ce_base_seq extends uvm_sequence #(ce_packet);
    `uvm_object_utils(ce_base_seq)

    function new(string name="ce_base_seq");
        super.new(name);
    endfunction

    task send_init_state();
        ce_packet pkt = ce_packet::type_id::create("init_pkt");
        start_item(pkt);

        pkt.is_init            = 1;
        pkt.start              = 0;
        pkt.bin_value          = 0;
        pkt.binCountInc        = 0;
        pkt.write_done         = 0;

        pkt.in_low             = 32'd0;
        pkt.in_range           = 9'd510;
        pkt.in_bitsLeft        = 5'd23;
        pkt.in_bufferedByte    = 8'hFF;
        pkt.in_numBufferedBytes= 8'd0;

        finish_item(pkt);
    endtask

    task send_bin(bit bin);
        ce_packet pkt = ce_packet::type_id::create("bin_pkt");
        start_item(pkt);

        pkt.is_init     = 0;
        pkt.start       = 1;
        pkt.bin_value   = bin;
        pkt.binCountInc = 1;

        // STATE WILL BE OVERRIDDEN BY DRIVER (feedback)
        pkt.in_low              = '0;
        pkt.in_range            = '0;
        pkt.in_bitsLeft         = '0;
        pkt.in_bufferedByte     = '0;
        pkt.in_numBufferedBytes = '0;

        finish_item(pkt);

    endtask
endclass


class ce_encode_bin_trm_seq extends ce_base_seq;

    `uvm_object_utils(ce_encode_bin_trm_seq)

    function new(string name = "ce_encode_bin_trm_seq");
        super.new(name);
    endfunction

    task body();

        bit bin_seq[7];

        send_init_state();

        // Bin sequence (MATCH RTL TB)
        bin_seq = '{0, 1, 0, 0, 1, 1, 0};

        foreach (bin_seq[i]) begin
            send_bin(bin_seq[i]);
            
            
            // `uvm_info(get_type_name(),
            //     $sformatf("Iteration %0d completed for BIN=%0d", i, bin_seq[i]),
            //     UVM_LOW)
        end

        //`uvm_info(get_type_name(), "Test sequence completed!", UVM_MEDIUM)
    endtask

endclass

// class ce_seqs extends uvm_sequence #(ce_packet);

//     `uvm_object_utils(ce_seqs)

//     function new(string name = "ce_seqs");
//         super.new(name);
//     endfunction

//     task body();

//       //HARD CODED VALUES CAN BE ASSIGN WHERE REQUIRED (DEPEND ON DUT)

//       ce_packet pkt;
//       pkt = ce_packet::type_id::create("pkt_1"); // WILL CREATE WHEN START NEW SEQUENCE 

//       repeat(5) begin
      
//           `uvm_do(pkt) // Randomize & send
//           // Or using base methods:
//           // start_item(pkt);
//           // pkt.randomize();
//           // finish_item(pkt);
          
//       end

//     endtask

// endclass