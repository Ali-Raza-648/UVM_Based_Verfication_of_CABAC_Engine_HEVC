// class ce_seqs extends uvm_sequence #(ce_packet);

// `uvm_object_utils(ce_seqs)

//     function new(string name = "ce_seqs");
//         super.new(name);
//     endfunction

//     task body();
        
//         //HARD CODED VALUES CAN BE ASSIGN WHERE REQUIRED (DEPEND ON DUT)

//         ce_packet pkt;
//         pkt = ce_packet::type_id::create("pkt_1"); // WILL CREATE WHEN START NEW SEQUENCE 

//         repeat(10) begin
        
//             `uvm_do(pkt) // Randomize & send
//             // Or using base methods:
//             // start_item(pkt);
//             // pkt.randomize();
//             // finish_item(pkt);
            
//         end

//     endtask

// endclass

class ce_base_seq extends uvm_sequence #(ce_packet);

  `uvm_object_utils(ce_base_seq)

  function new(string name = "ce_base_seq");
    super.new(name);
  endfunction

  // --------------------------
  // Send INIT transaction
  // --------------------------
  task send_init(bit [6:0] qp_val, bit [7:0] init_val);
    ce_packet pkt = ce_packet::type_id::create("init_pkt");

    start_item(pkt);
    pkt.init        = 1;
    pkt.qp          = qp_val;
    pkt.init_value  = init_val;
    pkt.update      = 0;
    pkt.bin_val     = 0;
    finish_item(pkt);

    // `uvm_info(get_type_name(),
    //   $sformatf("INIT sent: qp=%0d init_value=%0d", qp_val, init_val),
    //   UVM_MEDIUM)
  endtask

  // --------------------------
  // Send UPDATE transaction
  // --------------------------
  task send_update(bit bin_val);
    ce_packet pkt = ce_packet::type_id::create("update_pkt");

    start_item(pkt);
    pkt.init        = 0;
    pkt.qp          = 0;
    pkt.init_value  = 0;
    pkt.update      = 1;
    pkt.bin_val     = bin_val;
    finish_item(pkt);

    // `uvm_info(get_type_name(),
    //   $sformatf("UPDATE sent: bin=%0b", bin_val),
    //   UVM_MEDIUM)
  endtask

  // --------------------------
  // IDLE (no init, no update)
  // --------------------------
  task send_idle();
    ce_packet pkt = ce_packet::type_id::create("idle_pkt");

    start_item(pkt);
    pkt.init        = 0;
    pkt.qp          = 0;
    pkt.init_value  = 0;
    pkt.update      = 0;
    pkt.bin_val     = 0;
    finish_item(pkt);

    //`uvm_info(get_type_name(), "IDLE sent", UVM_LOW)

  endtask

  virtual task body();
    // overridden in derived sequence
  endtask

endclass

class ce_full_sequence extends ce_base_seq;

  `uvm_object_utils(ce_full_sequence)

  function new(string name = "ce_full_sequence");
    super.new(name);
  endfunction

  task body();

    bit update_seq [15];
    bit update_seq1 [5];

    `uvm_info(get_type_name(),
      "\n========== Running Full Context Model Test Sequence ==========\n",
      UVM_LOW)

    // ------------------------------------------------------
    //   MATCHES C++ TESTBENCH EXACTLY
    // ------------------------------------------------------

    // 0) Reset idle
    send_idle();

    // ------------------------------------------------------
    // 1) FIRST INIT
    // ------------------------------------------------------
    send_init(26, 154);

    // ------------------------------------------------------
    // 3) UPDATE SEQUENCE (15 bins)
    // Matches C++ bin sequence:
    // 1,1,0,1,0,0,1,1,1,0,1,1,0,1,0
    // ------------------------------------------------------
    update_seq = '{
        1,1,0,1,0,0,1,1,1,0,1,1,0,1,0
    };

    foreach(update_seq[i]) begin
      send_update(update_seq[i]);
    end


    // // ------------------------------------------------------
    // // 4) SECOND INIT
    // // ------------------------------------------------------
    send_init(9, 63);

    // // ------------------------------------------------------
    // // 5) UPDATE SEQUENCE (15 bins)
    // // Matches C++ bin sequence:
    // // 1,1,0,1,1
    // // ------------------------------------------------------

    update_seq1 = '{
        1,1,0,1,1
    };

    foreach(update_seq1[i]) begin
      send_update(update_seq1[i]);
    end


    // Final idle (optional)
    // send_idle();
     #5;
    `uvm_info(get_type_name(),
      "\n========== Full Sequence Completed ==========\n",
      UVM_LOW)

  endtask

endclass


// //================================================================================
// // Sequence 3: Multiple QP Values Test
// // Matches C Model Test 2
// //================================================================================
// class ce_seq_qp_sweep extends ce_base_seq;

//   `uvm_object_utils(ce_seq_qp_sweep)

//   function new(string name = "ce_seq_qp_sweep");
//     super.new(name);
//   endfunction

//   task body();
//     `uvm_info(get_type_name(), "\n                    === Sequence 3: QP Sweep Test ===", UVM_LOW)
    
//     // Test different QP and init_value combinations
//     send_init(0, 100);
//     send_idle();
    
//     send_init(10, 120);
//     send_idle();
    
//     send_init(26, 154);
//     send_idle();
    
//     send_init(40, 180);
//     send_idle();
    
//     send_init(51, 200);
//     send_idle();
    
//   endtask

// endclass


// //================================================================================
// // Sequence 4: Long Update Chain (Stress Test)
// //================================================================================
// class ce_seq_long_update extends ce_base_seq;

//   `uvm_object_utils(ce_seq_long_update)

//   function new(string name = "ce_seq_long_update");
//     super.new(name);
//   endfunction

//   task body();
//     `uvm_info(get_type_name(), "\n                    === Sequence 4: Long Update Chain ===", UVM_LOW)
    
//     // Initialize
//     send_init(26, 154);
    
//     // Long sequence with pattern
//     repeat(10) send_update(1);  // All MPS
//     repeat(10) send_update(0);  // All LPS
    
//     // Alternating pattern
//     repeat(20) begin
//       send_update(1);
//       send_update(0);
//     end
    
//     send_idle();
    
//   endtask

// endclass


// //================================================================================
// // Sequence 5: RTL Vector Test (matches C model Test 4)
// //================================================================================
// class ce_seq_rtl_vectors extends ce_base_seq;

//   `uvm_object_utils(ce_seq_rtl_vectors)

//   function new(string name = "ce_seq_rtl_vectors");
//     super.new(name);
//   endfunction

//   task body();
//     `uvm_info(get_type_name(), "\n                    === Sequence 5: RTL Test Vectors ===", UVM_LOW)
    
//     // Initialize with qp=30, init_value=168
//     send_init(30, 168);
    
//     // Update sequence: 1,0,1,1,0,1,0,1,1,0
//     send_update(1);
//     send_update(0);
//     send_update(1);
//     send_update(1);
//     send_update(0);
//     send_update(1);
//     send_update(0);
//     send_update(1);
//     send_update(1);
//     send_update(0);
    
//     send_idle();
    
//   endtask

// endclass


// //================================================================================
// // Sequence 6: Back-to-Back Init Test
// //================================================================================
// class ce_seq_back2back_init extends ce_base_seq;

//   `uvm_object_utils(ce_seq_back2back_init)

//   function new(string name = "ce_seq_back2back_init");
//     super.new(name);
//   endfunction

//   task body();
//     `uvm_info(get_type_name(), "\n                    === Sequence 6: Back-to-Back Init ===", UVM_LOW)
    
//     // Multiple inits without updates (re-initialization test)
//     send_init(10, 120);
//     send_init(20, 140);
//     send_init(30, 160);
//     send_init(40, 180);
    
//     send_idle();
    
//   endtask

// endclass


// //================================================================================
// // Sequence 7: Random Test
// //================================================================================
// class ce_seq_random extends ce_base_seq;

//   `uvm_object_utils(ce_seq_random)
  
//   rand int num_updates;
  
//   constraint num_updates_c {
//     num_updates inside {[10:50]};
//   }

//   function new(string name = "ce_seq_random");
//     super.new(name);
//   endfunction

//   task body();
//     bit random_bin;
    
//     `uvm_info(get_type_name(), "\n                    === Sequence 7: Random Test ===", UVM_LOW)
    
//     // Random initialization
//     send_init($urandom_range(0, 51), $urandom_range(100, 200));
    
//     // Random updates
//     repeat(num_updates) begin
//       random_bin = $urandom_range(0, 1);
//       send_update(random_bin);
//     end
    
//     send_idle();
    
//   endtask

// endclass


// //================================================================================
// // Sequence 8: State Transition Verification
// //================================================================================
// class ce_seq_state_transition extends ce_base_seq;

//   `uvm_object_utils(ce_seq_state_transition)

//   function new(string name = "ce_seq_state_transition");
//     super.new(name);
//   endfunction

//   task body();
//     `uvm_info(get_type_name(), "\n                    === Sequence 8: State Transition Test ===", UVM_LOW)
    
//     // Test MPS path (all 1s should increase state)
//     send_init(26, 154);
//     repeat(20) send_update(1);
//     send_idle();
    
//     // Test LPS path (all 0s should decrease state) 
//     send_init(26, 154);
//     repeat(20) send_update(0);
//     send_idle();
    
//     // Test mixed path
//     send_init(26, 154);
//     repeat(5) begin
//       send_update(1);
//       send_update(1);
//       send_update(0);
//     end
//     send_idle();
    
//   endtask

// endclass
