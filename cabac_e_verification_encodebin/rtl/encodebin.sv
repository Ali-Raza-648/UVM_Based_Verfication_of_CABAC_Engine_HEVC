module encode_bin (
    input  logic        clk,
    input  logic        rst_n,

    // Control
    input  logic        start,
    input  logic        bin_value,
    output logic        done,

    // Context interface
    input  logic [6:0]  ctx_state,
    input  logic        ctx_mps,
    output logic        ctx_update_mps,
    output logic        ctx_update_lps,

    // CABAC registers in
    input  logic [31:0] in_low,
    input  logic [8:0]  in_range,
    input  logic [4:0]  in_bitsLeft,
    input  logic [7:0]  in_bufferedByte,
    input  logic [7:0]  in_numBufferedBytes,

    // CABAC registers out
    output logic [31:0] out_low,
    output logic [8:0]  out_range,
    output logic [4:0]  out_bitsLeft,
    output logic [7:0]  out_bufferedByte,
    output logic [7:0]  out_numBufferedBytes,

    // writeout interface
    output logic        write_start,
    input  logic        write_done

    // input  logic [31:0] write_low_out,
    // input  logic [4:0]  write_bitsLeft_out,
    // input  logic [7:0]  write_bufferedByte_out,
    // input  logic [7:0]  write_numBufferedBytes_out
);


    // --------------------------------------------------
    // CABAC STATE REGISTERS (single source of truth)
    // --------------------------------------------------
    logic [31:0] uiLow;
    logic [8:0]  uiRange;
    logic [4:0]  bitsLeft;
    logic [7:0]  bufferedByte;
    logic [7:0]  numBufferedBytes;

    // assign out_low            = uiLow;
    // assign out_range          = uiRange;
    // assign out_bitsLeft       = bitsLeft;
    // assign out_bufferedByte   = bufferedByte;
    // assign out_numBufferedBytes = numBufferedBytes;

    // --------------------------------------------------
    // Static bin inputs (latched once per start)
    // --------------------------------------------------
    logic        bin_binValue;
    logic [6:0]  bin_ctx_state;
    logic        bin_ctx_mps;

    // --------------------------------------------------
    // LPSTable (64 x 4) and RenormTable (32)
    // Values from HM
    // --------------------------------------------------
    localparam logic [7:0] LPSTable [0:63][0:3] = '{
        '{8'd128,8'd176,8'd208,8'd240},
        '{8'd128,8'd167,8'd197,8'd227},
        '{8'd128,8'd158,8'd187,8'd216},
        '{8'd123,8'd150,8'd178,8'd205},
        '{8'd116,8'd142,8'd169,8'd195},
        '{8'd111,8'd135,8'd160,8'd185},
        '{8'd105,8'd128,8'd152,8'd175},
        '{8'd100,8'd122,8'd144,8'd166},
        '{8'd95 ,8'd116,8'd137,8'd158},
        '{8'd90 ,8'd110,8'd130,8'd150},
        '{8'd85 ,8'd104,8'd123,8'd142},
        '{8'd81 ,8'd99 ,8'd117,8'd135},
        '{8'd77 ,8'd94 ,8'd111,8'd128},
        '{8'd73 ,8'd89 ,8'd105,8'd122},
        '{8'd69 ,8'd85 ,8'd100,8'd116},
        '{8'd66 ,8'd80 ,8'd95 ,8'd110},
        '{8'd62 ,8'd76 ,8'd90 ,8'd104},
        '{8'd59 ,8'd72 ,8'd86 ,8'd99 },
        '{8'd56 ,8'd69 ,8'd81 ,8'd94 },
        '{8'd53 ,8'd65 ,8'd77 ,8'd89 },
        '{8'd51 ,8'd62 ,8'd73 ,8'd85 },
        '{8'd48 ,8'd59 ,8'd69 ,8'd80 },
        '{8'd46 ,8'd56 ,8'd66 ,8'd76 },
        '{8'd43 ,8'd53 ,8'd63 ,8'd72 },
        '{8'd41 ,8'd50 ,8'd59 ,8'd69 },
        '{8'd39 ,8'd48 ,8'd56 ,8'd65 },
        '{8'd37 ,8'd45 ,8'd54 ,8'd62 },
        '{8'd35 ,8'd43 ,8'd51 ,8'd59 },
        '{8'd33 ,8'd41 ,8'd48 ,8'd56 },
        '{8'd32 ,8'd39 ,8'd46 ,8'd53 },
        '{8'd30 ,8'd37 ,8'd43 ,8'd50 },
        '{8'd29 ,8'd35 ,8'd41 ,8'd48 },
        '{8'd27 ,8'd33 ,8'd39 ,8'd45 },
        '{8'd26 ,8'd31 ,8'd37 ,8'd43 },
        '{8'd24 ,8'd30 ,8'd35 ,8'd41 },
        '{8'd23 ,8'd28 ,8'd33 ,8'd39 },
        '{8'd22 ,8'd27 ,8'd32 ,8'd37 },
        '{8'd21 ,8'd26 ,8'd30 ,8'd35 },
        '{8'd20 ,8'd24 ,8'd29 ,8'd33 },
        '{8'd19 ,8'd23 ,8'd27 ,8'd31 },
        '{8'd18 ,8'd22 ,8'd26 ,8'd30 },
        '{8'd17 ,8'd21 ,8'd25 ,8'd28 },
        '{8'd16 ,8'd20 ,8'd23 ,8'd27 },
        '{8'd15 ,8'd19 ,8'd22 ,8'd25 },
        '{8'd14 ,8'd18 ,8'd21 ,8'd24 },
        '{8'd14 ,8'd17 ,8'd20 ,8'd23 },
        '{8'd13 ,8'd16 ,8'd19 ,8'd22 },
        '{8'd12 ,8'd15 ,8'd18 ,8'd21 },
        '{8'd12 ,8'd14 ,8'd17 ,8'd20 },
        '{8'd11 ,8'd14 ,8'd16 ,8'd19 },
        '{8'd11 ,8'd13 ,8'd15 ,8'd18 },
        '{8'd10 ,8'd12 ,8'd15 ,8'd17 },
        '{8'd10 ,8'd12 ,8'd14 ,8'd16 },
        '{8'd9  ,8'd11 ,8'd13 ,8'd15 },
        '{8'd9  ,8'd11 ,8'd12 ,8'd14 },
        '{8'd8  ,8'd10 ,8'd12 ,8'd14 },
        '{8'd8  ,8'd9  ,8'd11 ,8'd13 },
        '{8'd7  ,8'd9  ,8'd11 ,8'd12 },
        '{8'd7  ,8'd9  ,8'd10 ,8'd12 },
        '{8'd7  ,8'd8  ,8'd10 ,8'd11 },
        '{8'd6  ,8'd8  ,8'd9  ,8'd11 },
        '{8'd6  ,8'd7  ,8'd9  ,8'd10 },
        '{8'd6  ,8'd7  ,8'd8  ,8'd9  },
        '{8'd2  ,8'd2  ,8'd2  ,8'd2  }
    };

    localparam logic [3:0] RenormTable [0:31] = '{
        4'd6,4'd5,4'd4,4'd4,
        4'd3,4'd3,4'd3,4'd3,
        4'd2,4'd2,4'd2,4'd2,
        4'd2,4'd2,4'd2,4'd2,
        4'd1,4'd1,4'd1,4'd1,
        4'd1,4'd1,4'd1,4'd1,
        4'd1,4'd1,4'd1,4'd1,
        4'd1,4'd1,4'd1,4'd1
    };


    // --------------------------------------------------
    // FSM
    // --------------------------------------------------
    typedef enum logic [2:0] {
        ST_IDLE,
        ST_COMPUTE,
        ST_DO_LPS,
        ST_DO_MPS,
        ST_WRITE_WAIT,
        ST_DONE
    } state_e;

    state_e state, next_state;

    // --------------------------------------------------
    // Combinational signals
    // --------------------------------------------------
    logic [7:0] uiLPS;
    logic [3:0] numBits;
    logic       takeLPS;

    logic [7:0] uiLPS_c;
    logic [3:0] numBits_c;

    // assign uiLPS_c = LPSTable[bin_ctx_state][(uiRange >> 6) & 3];
    // assign numBits_c = RenormTable[uiLPS_c >> 3];

    
    // --------------------------------------------------
    // Sequential logic
    // --------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            uiLow <= '0;
            uiRange <= '0;
            bitsLeft <= '0;
            bufferedByte <= 8'hFF;
            numBufferedBytes <= '0;
            // uiLPS <= '0;
            // numBits <= '0;

            bin_binValue <= 0;
            bin_ctx_state <= 0;
            bin_ctx_mps <= 0;

            state <= ST_IDLE;
        end
        else begin
            state <= next_state;

            case (state)
                ST_IDLE: begin
                    if (start) begin
                        uiLow <= in_low;
                        uiRange <= in_range;
                        bitsLeft <= in_bitsLeft;
                        bufferedByte <= in_bufferedByte;
                        numBufferedBytes <= in_numBufferedBytes;

                        bin_binValue <= bin_value;
                        bin_ctx_state <= ctx_state;
                        bin_ctx_mps <= ctx_mps;
                    end
                end

                ST_COMPUTE: begin
                    // uiLPS   <= uiLPS_c;
                    // numBits <= numBits_c;
                end

                ST_DO_LPS: begin
                    uiLow   <= (uiLow + uiRange) << numBits;
                    uiRange <= uiLPS << numBits;
                    bitsLeft <= bitsLeft - numBits;
                end

                ST_DO_MPS: begin
                    if (uiRange < 256) begin
                        uiLow   <= uiLow << 1;
                        uiRange <= uiRange << 1;
                        bitsLeft <= bitsLeft - 1;
                    end
                    else begin
                        uiLow    <= uiLow;
                        uiRange  <= uiRange;
                        bitsLeft <= bitsLeft;
                    end
                end

                ST_WRITE_WAIT: begin
                    // if (write_done) begin
                    //     uiLow <= write_low_out;
                    //     bitsLeft <= write_bitsLeft_out;
                    //     bufferedByte <= write_bufferedByte_out;
                    //     numBufferedBytes <= write_numBufferedBytes_out;
                    // end
                end

                ST_DONE: begin
                    out_low                 <= uiLow;
                    out_range               <= uiRange;
                    out_bitsLeft            <= bitsLeft;
                    out_bufferedByte        <= bufferedByte;
                    out_numBufferedBytes    <= numBufferedBytes;
            
                end
            endcase
        end
    end

    // --------------------------------------------------
    // Combinational FSM + outputs
    // --------------------------------------------------
    always_comb begin
        next_state = state;
        done = 1'b0;
        write_start = 1'b0;
        ctx_update_mps = 1'b0;
        ctx_update_lps = 1'b0;

        uiLPS = LPSTable[bin_ctx_state][(uiRange >> 6) & 3];
        numBits = RenormTable[uiLPS >> 3];
        takeLPS = (bin_binValue != bin_ctx_mps);

        case (state)
            ST_IDLE: begin
                if (start) 
                next_state = ST_COMPUTE;
                else
                next_state = ST_IDLE;
            end

            ST_COMPUTE: begin
                next_state = takeLPS ? ST_DO_LPS : ST_DO_MPS;
            end

            ST_DO_LPS: begin
                ctx_update_lps = 1'b1;
                write_start = 1'b1;
                next_state = ST_WRITE_WAIT;
            end

            ST_DO_MPS: begin
                ctx_update_mps = 1'b1;
                if (uiRange < 256) begin
                    write_start = 1'b1;
                    next_state = ST_WRITE_WAIT;
                end
                else
                    next_state = ST_DONE;
            end

            ST_WRITE_WAIT: begin
                if (write_done) 
                    next_state = ST_DONE;
            end

            ST_DONE: begin
                done = 1'b1;
                next_state = ST_IDLE;
            end
        endcase
    end
endmodule
