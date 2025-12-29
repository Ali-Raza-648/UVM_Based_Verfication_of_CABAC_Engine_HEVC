module context_state_reg_normal (
    input  logic        clk,
    input  logic        rst_n,

    // Init interface
    input  logic        init,          // load initial state
    input  logic [7:0]  init_state,    // {state[6:1], mps[0]}

    // Update interface
    input  logic        update_mps,    // use m_aucNextStateMPS[]
    input  logic        update_lps,    // use m_aucNextStateLPS[]
    input  logic [7:0]  mps_next,      // next state if MPS transition used
    input  logic [7:0]  lps_next,      // next state if LPS transition used

    // Outputs
    output logic [7:0]  current_state, // full 8-bit state (same as m_ucState)
    output logic        mps            // bit0 of current_state
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= 8'd0;

        end 
        else if (init) begin
            // Equivalent to: setStateAndMps(ucState, ucMps)
            // init_state is already of the form {state[6:1], mps[0]}
            current_state <= init_state;

        end 
        else if (update_lps) begin
            // Equivalent to updateLPS(): m_ucState = m_aucNextStateLPS[m_ucState]
            current_state <= lps_next;

        end 
        else if (update_mps) begin
            // Equivalent to updateMPS(): m_ucState = m_aucNextStateMPS[m_ucState]
            current_state <= mps_next;

        end
        else begin 
            // hold value
            current_state <= current_state;
        end
    end

    // MPS output = LSB of context state
    assign mps = current_state[0];

endmodule
