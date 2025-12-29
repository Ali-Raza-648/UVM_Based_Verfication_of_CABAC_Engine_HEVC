class ce_packet extends uvm_sequence_item;

  //----------------------------------------
  // INPUT SIGNALS
  //----------------------------------------
  rand bit        init;          
  rand bit [6:0]  qp;            
  rand bit [7:0]  init_value;    

  rand bit        update;        
  rand bit        bin_val;       

  //----------------------------------------
  // OUTPUT SIGNALS
  //----------------------------------------
  bit [6:0]       state;         
  bit             mps;           
  bit [15:0]      entropy_bits;  
  bit [31:0]      bins_coded;    

  `uvm_object_utils_begin(ce_packet)
    `uvm_field_int(init,UVM_ALL_ON)
    `uvm_field_int(qp,UVM_ALL_ON)
    `uvm_field_int(init_value,UVM_ALL_ON)
    `uvm_field_int(update,UVM_ALL_ON)
    `uvm_field_int(bin_val,UVM_ALL_ON)
    //`uvm_field_int(state,UVM_ALL_ON)
    //`uvm_field_int(mps,UVM_ALL_ON)
    //`uvm_field_int(entropy_bits,UVM_ALL_ON)
    //`uvm_field_int(bins_coded,UVM_ALL_ON)
  `uvm_object_utils_end

  //----------------------------------------
  // Constructor
  //----------------------------------------
  function new(string name = "ce_packet");
    super.new(name);
  endfunction

  //----------------------------------------
  // CONSTRAINTS
  //----------------------------------------

  // init and update must never be asserted together
  constraint init_update_mutex {
    (init == 1) -> (update == 0);
    (update == 1) -> (init == 0);
  }

  // qp and init_value only matter when init=1
  constraint qp_init_valid {
    if (!init) {
      qp         == '0;
      init_value == '0;
    }
  }

  // Valid QP range
  constraint qp_range {
    qp inside {[0:51]};
  }

  //----------------------------------------
  // Display function
  //----------------------------------------
  function void display();
    $display("INPUT:  init=%0b, qp=%0d, init_value=%0d, update=%0b, bin_val=%0b", 
              init, qp, init_value, update, bin_val);
    $display("OUTPUT: state=%0d, mps=%0b, entropy_bits=0x%0h, bins_coded=%0d",
              state, mps, entropy_bits, bins_coded);
  endfunction

endclass

// class ce_packet extends uvm_sequence_item;

//   //----------------------------------------
//   // INPUT SIGNALS
//   //----------------------------------------
//   rand bit        init;          
//   rand bit [6:0]  qp;            
//   rand bit [7:0]  init_value;    

//   rand bit        update;        
//   rand bit        bin_val;       

//   //----------------------------------------
//   // OUTPUT SIGNALS
//   //----------------------------------------
//   bit [6:0]       state;         
//   bit             mps;           
//   bit [15:0]      entropy_bits;  
//   bit [31:0]      bins_coded;    

//   `uvm_object_utils_begin(ce_packet)
//     `uvm_field_int(init,UVM_ALL_ON)
//     `uvm_field_int(qp,UVM_ALL_ON)
//     `uvm_field_int(init_value,UVM_ALL_ON)
//     `uvm_field_int(update,UVM_ALL_ON)
//     `uvm_field_int(bin_val,UVM_ALL_ON)
//   `uvm_object_utils_end

//   //----------------------------------------
//   // Constructor
//   //----------------------------------------
//   function new(string name = "ce_packet");
//     super.new(name);
//   endfunction

//   //----------------------------------------
//   // CONSTRAINTS
//   //----------------------------------------

//   // init and update must never be asserted together
//   constraint init_update_mutex {
//     (init ==1) -> (update == 0);
//     (update ==1) -> (init == 0);
//   }

//   // qp and init_value only matter when init=1
//   constraint qp_init_valid {
//     if (!init) {
//       qp         == '0;
//       init_value == '0;
//     }
//   }

//   // bin_val only matters when update=1
//   //   constraint update_bin_valid {
//   //     if (!update)
//   //       bin_val == 0;
//   //   }

//   // update and init must be 1-cycle pulses
//   // (randomization-friendly rule)
//   constraint pulse_behavior {
//     // Nothing needed — driver enforces pulse length
//     // but this prevents both being static 1s
//     init  inside {0,1};
//     update inside {0,1};
//     qp inside {[0:51]};
//   }


//   //----------------------------------------
//   // Display function
//   //----------------------------------------
//   function void display();
//     $display("init=%0b, qp=%0d, init_value=%0d | update=%0b, bin_val=%0b || state=%0d, mps=%0b, entropy_bits=%0d, bins_coded=%0d",
//               init, qp, init_value,
//               update, bin_val,
//               state, mps, entropy_bits, bins_coded);
//   endfunction

// endclass
