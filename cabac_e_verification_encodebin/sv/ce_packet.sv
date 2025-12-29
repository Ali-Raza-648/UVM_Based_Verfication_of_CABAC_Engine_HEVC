class ce_packet extends uvm_sequence_item;

    // +++++++++++++++++++++ INPUTS +++++++++++++++++++++

    // Operation control

    rand logic start;     
    rand logic bin_value;

    // Context model interface

    rand logic [6:0] ctx_state;
    rand logic ctx_mps;          

    // CABAC core registers (in/out)

    rand logic [31:0] in_low;
    rand logic [8:0] in_range;   
    rand logic [4:0] in_bitsLeft;   
    rand logic [7:0] in_bufferedByte;
    rand logic [7:0] in_numBufferedBytes;

    // Writeout (testAndWriteOut) handshake with writeout_top

     logic write_done = 0;
    
    // Values returned by writeout_top after write_done

    //  logic [31:0] write_low_out = '0;
    //  logic [4:0] write_bitsLeft_out  = '0;
    //  logic [7:0] write_bufferedByte_out = '0;
    //  logic [7:0] write_numBufferedBytes_out = '0;

    // +++++++++++++++++++++ OUTPUTS +++++++++++++++++++++
    
    logic done;

    logic ctx_update_mps; 
    logic ctx_update_lps;  

    logic [31:0] out_low;
    logic [8:0] out_range;
    logic [4:0] out_bitsLeft;
    logic [7:0] out_bufferedByte;
    logic [7:0] out_numBufferedBytes;

    logic write_start;


    `uvm_object_utils_begin(ce_packet)
        `uvm_field_int(start,UVM_ALL_ON)
        `uvm_field_int(bin_value,UVM_ALL_ON)
        `uvm_field_int(ctx_state,UVM_ALL_ON)
        `uvm_field_int(ctx_mps,UVM_ALL_ON)
        `uvm_field_int(in_low,UVM_ALL_ON)
        `uvm_field_int(in_range,UVM_ALL_ON)
        `uvm_field_int(in_bitsLeft,UVM_ALL_ON)
        `uvm_field_int(in_bufferedByte,UVM_ALL_ON)
        `uvm_field_int(in_numBufferedBytes,UVM_ALL_ON)
        `uvm_field_int(write_done,UVM_ALL_ON)
        // `uvm_field_int(write_low_out,UVM_ALL_ON)
        // `uvm_field_int(write_bitsLeft_out,UVM_ALL_ON)
        // `uvm_field_int(write_bufferedByte_out,UVM_ALL_ON)
        // `uvm_field_int(write_numBufferedBytes_out,UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "ce_packet");
        super.new(name);
    endfunction

    //ADDING CONSTRAINT IF REQUIRED


endclass