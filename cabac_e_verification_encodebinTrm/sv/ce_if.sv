interface ce_if(input logic clk, input logic rst_n);

    // ================= INPUTS TO DUT =================
    logic start;
    logic bin_value;
    logic [31:0] binCountInc;

    logic [31:0] in_low;
    logic [8:0]  in_range;
    logic [4:0]  in_bitsLeft;
    logic [7:0]  in_bufferedByte;
    logic [7:0]  in_numBufferedBytes;

    logic write_done;   // <<< REQUIRED

    // ================= OUTPUTS FROM DUT =================
    logic done;
    logic [31:0] binsCoded;

    logic [31:0] out_low;
    logic [8:0]  out_range;
    logic [4:0]  out_bitsLeft;
    logic [7:0]  out_bufferedByte;
    logic [7:0]  out_numBufferedBytes;

    logic write_start;  // handshake initiator

endinterface
