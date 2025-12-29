module tb_context_model;

    // Clock and reset
    logic clk;
    logic rst_n;
    
    // DUT signals

    logic        init;
    logic [6:0]  qp;
    logic [7:0]  init_value;
    logic        update;
    logic        bin_val;

    logic [6:0]  state;
    logic        mps;
    logic [15:0] entropy_bits;
    logic [31:0] bins_coded;

    // Clock generation (10ns period = 100MHz)

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // DUT instantiation
    context_model_top cntx_dut (
        .clk(clk),
        .rst_n(rst_n),
        .init(init),
        .qp(qp),
        .init_value(init_value),
        .update(update),
        .bin_val(bin_val),
        .state(state),
        .mps(mps),
        .entropy_bits(entropy_bits),
        .bins_coded(bins_coded)
    );


    initial begin

        // Initialize signals

        $display("\n=== Reset ===");

        rst_n = 0;
        init = 0;
        qp = 0;
        init_value = 0;
        update = 0;
        bin_val = 0;

        @(posedge clk);
        #1;
        $display("Time=%0t | OUTPUT: state=%0d, mps=%0b, entropy_bits=0x%0h, bins_coded=%0d",$time, state, mps, entropy_bits, bins_coded);

        // Reset
        #10;
        rst_n = 1;
        #10;

        $display("=== Initialization 1 ===");

        @(negedge clk);

        init = 1;
        qp = 26;
        init_value = 154;
        bin_val = 0;
        // update = 1;

        $display("Time=%0t | INPUT: init=1, qp=%0d, init_value=%0d", $time, qp, init_value);
        
        @(posedge clk);
        #1;
        $display("Time=%0t | OUTPUT: state=%0d, mps=%0b, entropy_bits=0x%0h, bins_coded=%0d",$time, state, mps, entropy_bits, bins_coded);

        init = 0;
        qp = 0;
        init_value = 0;

        $display("\n=== Update Sequence 1===");

        // Update sequence: 1,1,0,1,0,0
        test_update(0, 1);
        test_update(1, 1);
        test_update(2, 0);
        test_update(3, 1);
        test_update(4, 0);
        test_update(5, 0);

        // Initialize signals
        // rst_n = 0;
        // init = 0;
        // qp = 0;
        // init_value = 0;
        // update = 0;
        // bin_val = 0;


        // // Reset
        // #10;
        // rst_n = 1;
        // #10;

        // @(posedge clk);
        // #1;
        // $display("Time=%0t | OUTPUT: state=%0d, mps=%0b, entropy_bits=0x%0h, bins_coded=%0d",$time, state, mps, entropy_bits, bins_coded);
         
         
        // $display("=== Initialization 2 ===");
        
        // @(negedge clk);
        // init = 1;
        // qp = 23;
        // init_value = 132;
        // bin_val = 0;

        // $display("Time=%0t | INPUT: init=1, qp=%0d, init_value=%0d", $time, qp, init_value);
        
        // @(posedge clk);
        // #1;
        // $display("Time=%0t | OUTPUT: state=%0d, mps=%0b, entropy_bits=0x%0h, bins_coded=%0d",$time, state, mps, entropy_bits, bins_coded);
        
        // init = 0;
        // qp = 0;
        // init_value = 0;

        // $display("\n=== Update Sequence 2===");

        // // Update sequence: 1,1,0,1,0,0,1,1,1,0,1,1,0,1,0

        // test_update(0, 1);
        // test_update(1, 1);
        // test_update(2, 0);
        // test_update(3, 1);
        // test_update(4, 0);
        // test_update(5, 0);
        // test_update(6, 1);
        // test_update(7, 1);
        // test_update(8, 1);
        // test_update(9, 0);
        // test_update(10, 1);
        // test_update(11, 1);
        // test_update(12, 0);
        // test_update(13, 1);
        // test_update(14, 0);

        // // Idle
        // @(posedge clk);
        // update = 0;
        
        #50;
        $display("\n========== Test Complete ==========\n");
        $finish;
    end

    // Task to send update and display results
    task test_update(input int cycle, input logic bin);
        @(negedge clk);
        update = 1;
        bin_val = bin;
        
        // Wait for combinational logic to settle
        @(posedge clk);
        #1;
        
        $display("Cycle %0d INPUT:  update=1 bin_val=%0b | OUTPUT: state=%0d mps=%0b entropy_bits=0x%0h bins=%0d", 
                 cycle, bin, state, mps, entropy_bits, bins_coded);
    endtask

endmodule