// 64 bit option for AWS labs
-64

-uvmhome /home/cc/mnt/XCELIUM2309/tools/methodology/UVM/CDNS-1.1d

+UVM_TESTNAME=testbench_lib
+UVM_VERBOSITY=UVM_HIGH
+SVSEED=random

-timescale 1ns/1ps

//-gui 
//-access 
//rwc

// include directories
//*** add incdir include directories here

-incdir ../sv

+define+FAST_BIT_EST

// compile files
//*** add compile files here

../sv/ce_pkg.sv
../sv/ce_if.sv

// RTL INCLUDING
../rtl/context_state_reg_FAST.sv
../rtl/entrop_bits_LUTs.sv
../rtl/entropy_bits_LUT_FAST_BIT.sv
../rtl/init_logic.sv 
../rtl/next_state_lut.sv
../rtl/state_register.sv
../rtl/state_Transitions.sv
../rtl/context_model_top.sv

top.sv