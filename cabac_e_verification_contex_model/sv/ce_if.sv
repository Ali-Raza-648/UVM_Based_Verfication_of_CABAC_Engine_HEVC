interface ce_if(input logic clk,input logic rst_n);

    //INPUTS  
    
    // Initialization interface  
    logic init;  
    logic [6:0] qp;  
    logic [7:0] init_value;  
      
    // Update interface  
    logic update;  
    logic bin_val; 

    //OUTPUTS 
      
    // Read interface  
    logic [6:0] state;  
    logic mps;  
    logic [15:0] entropy_bits;  
    logic [31:0] bins_coded;

    //EXTRA CONTROL SIGNAL

    logic monstart;  
    
endinterface