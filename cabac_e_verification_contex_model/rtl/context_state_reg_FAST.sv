module context_state_reg_fast (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        init,
    input  logic [7:0]  init_state,
    input  logic        update,          // when 1, apply next_state_fast
    input  logic [7:0]  next_state_fast,
    output logic [7:0]  current_state,
    output logic        mps
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= 8'd0;
        end
        else if (init) begin
            current_state <= init_state;
        end
        else if (update) begin
            current_state <= next_state_fast;
        end
        else begin
            current_state <= current_state;
        end
    end

    assign mps = current_state[0];
endmodule