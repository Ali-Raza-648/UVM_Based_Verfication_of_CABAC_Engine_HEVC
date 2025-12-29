module next_state_lut (
    input  logic [7:0] state_in,
    input  logic       bin_val,
    output logic [7:0] next_state
);
    logic [7:0] mps_ns, lps_ns;

    mps_transition_lut mps_lut(.state_in(state_in), .next_state(mps_ns));
    lps_transition_lut lps_lut(.state_in(state_in), .next_state(lps_ns));

    always_comb begin
        // if LSB of index equals bin_val -> use MPS table (same as C++ condition)
        if (state_in[0] == bin_val)
            next_state = mps_ns;
        else
            next_state = lps_ns;
    end
endmodule