
package ram_pkg;
import uvm_pkg::*;

  `include "uvm_macros.svh"
  
  `include "ram_wtrans.sv"
  `include "ram_base_wseqs.sv"
  `include "ram_wseqr.sv"
  `include "ram_wdr.sv"
  `include "ram_wmon.sv"
  `include "ram_wagent.sv"
  
  `include "ram_rtrans.sv"
  `include "ram_base_rseqs.sv"
  `include "ram_rseqr.sv"
  `include "ram_rdr.sv"
  `include "ram_rmon.sv"
  `include "ram_ragent.sv"
  
 `include "ram_sb.sv"
  
  `include "ram_env.sv"
  `include "ram_base_test.sv"
  
   
   //testcase
   `include "ram_low_rng_base_wseqs.sv"
   `include "ram_simple_base_rseqs.sv"
   `include "ram_low_rng_data_test.sv"
   `include "ram_wrt_only_wseqs.sv"
   `include "ram_rd_only_rseqs.sv"
   `include "ram_only_wrt_test.sv"
   `include "ram_test.sv"
  
endpackage