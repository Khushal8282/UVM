




`include "fifo_define.sv"
`include "fifo_inf.sv"
package fifo_pkg;

   import uvm_pkg::*;
   `include "uvm_macros.svh"

   //transition class
   `include "fifo_trans.sv"

   // sequence
   `include "fifo_base_seqs.sv"

    //sequencer
   `include "fifo_seqr.sv"
    
   //driver
   `include "fifo_drv.sv"

   //monitor
   `include "fifo_mon.sv"

   // agent
   `include "fifo_agent.sv"

   //scoreboard
   `include "fifo_sb.sv"

   //envirnoment
   `include "fifo_env.sv"

   //base test
   `include "fifo_base_test.sv"

   //testcases
       // 1: Normal TestCase
	     `include "fifo_nrml_seqs.sv"
	     `include "fifo_nrml_testcase.sv"

endpackage   
