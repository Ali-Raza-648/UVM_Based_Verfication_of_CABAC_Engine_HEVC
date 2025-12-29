module trm_env_model (
    input  logic clk,
    input  logic rst_n,

    // Control from TB / UVM
    input  logic start_i,
    input  logic bin_value_i,
    input  logic [31:0] binCountInc_i,

    // DUT outputs (observe)
    input  logic [31:0] dut_out_low,
    input  logic [8:0]  dut_out_range,
    input  logic [4:0]  dut_out_bitsLeft,
    input  logic [7:0]  dut_out_bufferedByte,
    input  logic [7:0]  dut_out_numBufferedBytes,
    input  logic        dut_write_start,

    // DUT inputs (drive)
    output logic [31:0] dut_in_low,
    output logic [8:0]  dut_in_range,
    output logic [4:0]  dut_in_bitsLeft,
    output logic [7:0]  dut_in_bufferedByte,
    output logic [7:0]  dut_in_numBufferedBytes,
    output logic        dut_write_done
);

    // Internal feedback registers
    logic [31:0] low_r;
    logic [8:0]  range_r;
    logic [4:0]  bitsLeft_r;
    logic [7:0]  bufferedByte_r;
    logic [7:0]  numBufferedBytes_r;

    // Initial CABAC state
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            low_r              <= 0;
            range_r            <= 9'd510;
            bitsLeft_r         <= 5'd23;
            bufferedByte_r     <= 8'hFF;
            numBufferedBytes_r <= 0;
        end
        else if (dut_write_start || dut_out_range != 0) begin
            // Update feedback state AFTER operation
            low_r              <= dut_out_low;
            range_r            <= dut_out_range;
            bitsLeft_r         <= dut_out_bitsLeft;
            bufferedByte_r     <= dut_out_bufferedByte;
            numBufferedBytes_r <= dut_out_numBufferedBytes;
        end
    end

    // Drive feedback back to DUT
    assign dut_in_low              = low_r;
    assign dut_in_range            = range_r;
    assign dut_in_bitsLeft         = bitsLeft_r;
    assign dut_in_bufferedByte     = bufferedByte_r;
    assign dut_in_numBufferedBytes = numBufferedBytes_r;

    // Writeout handshake model (1-cycle latency)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            dut_write_done <= 0;
        else begin
            dut_write_done <= dut_write_start;
        end
    end

endmodule