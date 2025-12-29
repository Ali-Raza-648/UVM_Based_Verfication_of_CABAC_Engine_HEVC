class ce_packet extends uvm_sequence_item;

    // INPUTS (Driven by driver)
    logic start;
    logic bin_value;
    logic [31:0] binCountInc;

    // CABAC state (input)
    logic [31:0] in_low;
    logic [8:0]  in_range;
    logic [4:0]  in_bitsLeft;
    logic [7:0]  in_bufferedByte;
    logic [7:0]  in_numBufferedBytes;

    logic write_done;


    // OUTPUTS (Sampled by monitor ONLY — no field macros)
    logic done;
    logic [31:0] binsCoded;
    logic [31:0] out_low;
    logic [8:0]  out_range;
    logic [4:0]  out_bitsLeft;
    logic [7:0]  out_bufferedByte;
    logic [7:0]  out_numBufferedBytes;
    logic write_start;

    bit is_init;

    `uvm_object_utils_begin(ce_packet)
        `uvm_field_int(start, UVM_ALL_ON)
        `uvm_field_int(bin_value, UVM_ALL_ON)
        `uvm_field_int(binCountInc, UVM_ALL_ON)
        `uvm_field_int(in_low, UVM_ALL_ON)
        `uvm_field_int(in_range, UVM_ALL_ON)
        `uvm_field_int(in_bitsLeft, UVM_ALL_ON)
        `uvm_field_int(in_bufferedByte, UVM_ALL_ON)
        `uvm_field_int(in_numBufferedBytes, UVM_ALL_ON)
        `uvm_field_int(write_done, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name="ce_packet");
        super.new(name);
    endfunction

endclass
