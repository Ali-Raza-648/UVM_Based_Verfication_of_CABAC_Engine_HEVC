module entropy_bits_lut (
    input  logic [7:0]  state_in,
    input  logic        bin_val,
    output logic [15:0] entropy_bits
);

    // ROM storing m_entropyBits values
    localparam int ROM_SIZE = 128;


    // ------------------------------------------------------------
    // Normal entropy table
    // ------------------------------------------------------------
    localparam logic [15:0] entropy_rom [0:ROM_SIZE-1] = '{
        16'h8000, 16'h8000, 16'h76DA, 16'h89A0, 16'h6E92, 16'h9340, 16'h670A, 16'h9CDF,
        16'h6029, 16'hA67F, 16'h59DD, 16'hB01F, 16'h5413, 16'hB9BF, 16'h4EBF, 16'hC35F,
        16'h49D3, 16'hCCFF, 16'h4546, 16'hD69E, 16'h410D, 16'hE03E, 16'h3D22, 16'hE9DE,
        16'h397D, 16'hF37E, 16'h3619, 16'hFD1E, 16'h32EE, 16'h106BE, 16'h2FFA, 16'h1105D,
        16'h2D37, 16'h119FD, 16'h2AA2, 16'h1239D, 16'h2836, 16'h12D3D, 16'h25F2, 16'h136DD,
        16'h23D1, 16'h1407C, 16'h21D2, 16'h14A1C, 16'h1FF2, 16'h153BC, 16'h1E2F, 16'h15D5C,
        16'h1C87, 16'h166FC, 16'h1AF7, 16'h1709B, 16'h197F, 16'h17A3B, 16'h181D, 16'h183DB,
        16'h16D0, 16'h18D7B, 16'h1595, 16'h1971B, 16'h146C, 16'h1A0BB, 16'h1354, 16'h1AA5A,
        16'h124C, 16'h1B3FA, 16'h1153, 16'h1BD9A, 16'h1067, 16'h1C73A, 16'h0F89, 16'h1D0DA,
        16'h0EB7, 16'h1DA79, 16'h0DF0, 16'h1E419, 16'h0D34, 16'h1EDB9, 16'h0C82, 16'h1F759,
        16'h0BDA, 16'h200F9, 16'h0B3C, 16'h20A99, 16'h0AA5, 16'h21438, 16'h0A17, 16'h21DD8,
        16'h0990, 16'h22778, 16'h0911, 16'h23118, 16'h0898, 16'h23AB8, 16'h0826, 16'h24458,
        16'h07BA, 16'h24DF7, 16'h0753, 16'h25797, 16'h06F2, 16'h26137, 16'h0696, 16'h26AD7,
        16'h063F, 16'h27477, 16'h05ED, 16'h27E17, 16'h059F, 16'h287B6, 16'h0554, 16'h29156,
        16'h050E, 16'h29AF6, 16'h04CC, 16'h2A497, 16'h048D, 16'h2AE35, 16'h0451, 16'h2B7D6,
        16'h0418, 16'h2C176, 16'h03E2, 16'h2CB15, 16'h03AF, 16'h2D4B5, 16'h037F, 16'h2DE55
    };

    // Compute index using XOR
    logic [7:0] index;
    assign index = state_in ^ {7'b0, bin_val};  // XOR with LSB

    // Output from ROM
    assign entropy_bits = (index < ROM_SIZE) ? entropy_rom[index] : 16'h0;

endmodule
