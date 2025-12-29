interface ce_if(input logic clk, input logic rst_n);

    // +++++++++++++++++++++ INPUTS +++++++++++++++++++++

    // Operation control

    logic start;       // start encodeBin operation (one bin)
    logic bin_value;   // bin to encode (0 or 1)

    // Context model interface

    logic [6:0] ctx_state;   // pStateIdx (0..63)
    logic ctx_mps;           // current MPS (0/1)

    // CABAC core registers (in/out)

    logic [31:0] in_low;
    logic [8:0] in_range;      // range fits up to 510 -> 9 bits
    logic [4:0] in_bitsLeft;   // bits left (up to 23)
    logic [7:0] in_bufferedByte;
    logic [7:0] in_numBufferedBytes;

    // Writeout (testAndWriteOut) handshake with writeout_top

    logic write_done;    // acknowledged by writeout_top

    // Values returned by writeout_top after write_done

    // logic [31:0] write_low_out;
    // logic [4:0] write_bitsLeft_out;
    // logic [7:0] write_bufferedByte_out;
    // logic [7:0] write_numBufferedBytes_out;

    // +++++++++++++++++++++ OUTPUTS +++++++++++++++++++++

    // Operation control
    
    logic done;   // one-cycle pulse when finished
    
    // Context model interface

    logic ctx_update_mps;    // pulse -> context_state_reg should apply MPS transition
    logic ctx_update_lps;    // pulse -> context_state_reg should apply LPS transition
    
    // CABAC core registers (in/out)

    logic [31:0] out_low;
    logic [8:0] out_range;
    logic [4:0] out_bitsLeft;
    logic [7:0] out_bufferedByte;
    logic [7:0] out_numBufferedBytes;

    // Writeout (testAndWriteOut) handshake with writeout_top

    logic write_start;   // pulse to start writeout process

    // Extra Control

    logic monstart;

endinterface