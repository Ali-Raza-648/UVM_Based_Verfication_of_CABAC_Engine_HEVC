module entropy_bits_lut_FAST_BIT (
    input  logic [7:0]  state_in,
    input  logic        bin_val,
    output logic [15:0] entropy_bits
);

    // ROM storing m_entropyBits values
    localparam int ROM_SIZE = 128;

    // ------------------------------------------------------------
    // FAST_BIT_EST entropy table
    // ------------------------------------------------------------
    localparam logic [15:0] entropy_rom [0:ROM_SIZE-1] = '{
        16'h7B23, 16'h85F9, 16'h74A0, 16'h8CBC, 16'h6EE4, 16'h9354, 16'h67F4, 16'h9C1B,
        16'h60B0, 16'hA62A, 16'h5A9C, 16'hAF5B, 16'h548D, 16'hB955, 16'h4F56, 16'hC2A9,
        16'h4A87, 16'hCBF7, 16'h45D6, 16'hD5C3, 16'h4144, 16'hE01B, 16'h3D88, 16'hE937,
        16'h39E0, 16'hF2CD, 16'h3663, 16'hFC9E, 16'h3347, 16'h10600, 16'h3050, 16'h10F95,
        16'h2D4D, 16'h11A02, 16'h2AD3, 16'h12333, 16'h286E, 16'h12CAD, 16'h2604, 16'h136DF,
        16'h2425, 16'h13F48, 16'h21F4, 16'h149C4, 16'h203E, 16'h1527B, 16'h1E4D, 16'h15D00,
        16'h1C99, 16'h166DE, 16'h1B18, 16'h17017, 16'h19A5, 16'h17988, 16'h1841, 16'h18327,
        16'h16DF, 16'h18D50, 16'h15D9, 16'h19547, 16'h147C, 16'h1A083, 16'h138E, 16'h1A8A3,
        16'h1251, 16'h1B418, 16'h1166, 16'h1BD27, 16'h1068, 16'h1C77B, 16'h0F7F, 16'h1D18E,
        16'h0EDA, 16'h1D91A, 16'h0E19, 16'h1E254, 16'h0D4F, 16'h1EC9A, 16'h0C90, 16'h1F6E0,
        16'h0C01, 16'h1FEF8, 16'h0B5F, 16'h208B1, 16'h0AB6, 16'h21362, 16'h0A15, 16'h21E46,
        16'h0988, 16'h2285D, 16'h0934, 16'h22EA8, 16'h08A8, 16'h239B2, 16'h081D, 16'h24577,
        16'h07C9, 16'h24CE6, 16'h0763, 16'h25663, 16'h0710, 16'h25E8F, 16'h06A0, 16'h26A26,
        16'h0672, 16'h26F23, 16'h05E8, 16'h27EF8, 16'h05BA, 16'h284B5, 16'h055E, 16'h29057,
        16'h050C, 16'h29BAB, 16'h04C1, 16'h2A674, 16'h04A7, 16'h2AA5E, 16'h046F, 16'h2B32F,
        16'h041F, 16'h2C0AD, 16'h03E7, 16'h2CA8D, 16'h03BA, 16'h2D323, 16'h010C, 16'h3BFBB
    };

    // Compute index using XOR
    logic [7:0] index;
    assign index = state_in ^ {7'b0, bin_val};  // XOR with LSB

    // Output from ROM
    assign entropy_bits = (index < ROM_SIZE) ? entropy_rom[index] : 16'h0;

endmodule
