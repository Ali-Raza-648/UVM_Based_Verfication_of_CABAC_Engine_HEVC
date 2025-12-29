module context_model_top (  
    input  logic        clk,  
    input  logic        rst_n,  
      
    // Initialization interface  
    input  logic        init,  
    input  logic [6:0]  qp,  
    input  logic [7:0]  init_value,  
      
    // Update interface  
    input  logic        update,  
    input  logic        bin_val,  
      
    // Read interface  
    output logic [6:0]  state,  
    output logic        mps,  
    output logic [15:0] entropy_bits,  
    output logic [31:0] bins_coded  
);  

    // Bins Counter
    logic [31:0] bins_counter;

    // Instantiate and connect all sub-modules

    //---------------------------------------Output
    // Internal Connections
    //---------------------------------------
    logic [7:0] state_reg_out, init_state_val;
    logic mps_reg_out;
    logic [7:0] mps_next_val, lps_next_val, next_state_fast;


    //---------------------------------------
    // Init_Logic
    //---------------------------------------
    context_init_logic cil_uut(
        .qp(qp),        
        .init_value(init_value),
        .init_state(init_state_val)
    );


    `ifdef FAST_BIT_EST
    //---------------------------------------
    // Next State Fast
    //---------------------------------------
    next_state_lut nsl(
        .state_in(state_reg_out),
        .bin_val(bin_val),
        .next_state(next_state_fast)
    );

    //---------------------------------------
    // State_Register Instantiation Fast
    //---------------------------------------
    context_state_reg_fast csr_fast_uut(
        .clk(clk),
        .rst_n(rst_n),
        .init(init),
        .init_state(init_state_val),
        .update(update),
        .next_state_fast(next_state_fast),
        .current_state(state_reg_out),
        .mps(mps_reg_out)

    );
    //---------------------------------------
    // Entropy_Bits_LUTs_FAST_BIT
    //---------------------------------------
    entropy_bits_lut_FAST_BIT ebl_fast_uut(
        .state_in(state_reg_out),
        .bin_val(bin_val),
        .entropy_bits(entropy_bits)
    );

    `else

    //---------------------------------------
    // State_Transition LUT (MPS)
    //---------------------------------------
    mps_transition_lut mtl_uut(
        .state_in(state_reg_out),     
        .next_state(mps_next_val)
    );

    //---------------------------------------
    // State_Transition LUT (LPS)
    //---------------------------------------
    lps_transition_lut ltl_uut(
        .state_in(state_reg_out),
        .next_state(lps_next_val)
    );

    //---------------------------------------
    // State_Register Instantiation Normal
    //---------------------------------------
    context_state_reg_normal csr_normal_uut(
        .clk(clk),
        .rst_n(rst_n),
        .init(init),
        .init_state(init_state_val),
        .update_mps(update & (bin_val)),
        .update_lps(update & (~bin_val)),
        .mps_next(mps_next_val),
        .lps_next(lps_next_val),
        .current_state(state_reg_out),
        .mps(mps_reg_out)
    );

    //---------------------------------------
    // Entropy_Bits_LUTs
    //---------------------------------------
    entropy_bits_lut ebl_uut(
        .state_in(state_reg_out),
        .bin_val(bin_val),
        .entropy_bits(entropy_bits)
    );

    `endif




    //---------------------------------------
    // Bins Counter Logic
    //---------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            bins_counter <= 0;
        else if (update)
            bins_counter <= bins_counter + 1;
    end

    assign state = state_reg_out[7:1];
    assign mps = state_reg_out[0];
    assign bins_coded = bins_counter;


endmodule