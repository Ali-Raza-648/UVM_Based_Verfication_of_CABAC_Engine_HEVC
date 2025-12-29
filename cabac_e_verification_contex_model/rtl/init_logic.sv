module context_init_logic (
    input  logic [6:0]  qp,          // QP value
    input  logic [7:0]  init_value,  // Init value
    output logic [7:0]  init_state   // Calculated init state
);

    // Internal signals
    logic signed [7:0] slope;
    logic signed [7:0] offset;
    logic signed [15:0] temp;  // to hold slope*qp
    logic signed [15:0] state_calc;
    logic [6:0] qp_clip;

    logic        mp_state;
    logic [6:0]  prob_state;
    logic [7:0]  uc_state;




    always_comb begin
        qp_clip = (qp > 7'd51) ? 7'd51 : qp;        // Cliping the Qp (0 to 51)

        // Compute slope = (initValue >> 4) * 5 - 45
        slope = ((init_value[7:4] << 2 ) + init_value[7:4]) - 45;   // ((init_value[7:4] << 2 ) + init_value[7:4]) => init_value[7:4] * 5

        // Compute offset = ((initValue & 15) << 3) - 16
        offset = ((init_value[3:0] << 3) - 16);

        // Multiply slope * qp
        temp = slope * qp_clip;

        // Right shift by 4
        state_calc = (temp >>> 4) + offset;



        // Clip result to [1,126]
        if (state_calc < 1)
            uc_state = 8'd1;
        else if (state_calc > 126)
            uc_state = 8'd126;
        else
            uc_state = state_calc[7:0];
    

        // ------------------------------------------------------------
        // MPS + probability state encoding
        // ------------------------------------------------------------
        mp_state = (uc_state >= 8'd64);
        if (mp_state)
            prob_state = uc_state - 8'd64;
        else
            prob_state = 8'd63 - uc_state;

            init_state = {prob_state, mp_state};  // State + mps value as LSB
    end
endmodule
