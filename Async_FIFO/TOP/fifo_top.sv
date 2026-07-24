

module tb_top();

  import uvm_pkg::*;
  import fifo_pkg::*; 	  
  `include "uvm_macros.svh"

  bit wclk;				// wclk=100 MHz
  bit rclk;				// rclk=50 MHz
  
  fifo_inf inf(wclk,rclk);
  
 // DUT instantiation 
  async_fifo  dut( .write_clk(wclk),
		 .data_in(inf.wr_data),
		 .wr_enb(inf.wr_enb),
		 .read_clk(rclk),
		 .reset_n(inf.rst_n),
		 .rd_enb(inf.rd_enb),
		 .data_out(inf.rd_data),
		 .full(inf.fifo_full),
		 .empty(inf.fifo_empty),
		 .almost_empty(inf.almost_empty),
		 .almost_full(inf.almost_full)
	       );  

 // wclk generation
   always #5 wclk=~wclk;
 
 // rclk generation
   always #10 rclk=~rclk;

 // W_clk initialization
  initial begin
   inf.rst_n=1'b0;
   @(posedge wclk)inf.rst_n=1'b1;
   end

 // R_clk initialization
  initial begin
   inf.rst_n=1'b0;
   @(posedge rclk)inf.rst_n=1'b1;
   end

  initial begin
   uvm_config_db #(virtual fifo_inf)::set(null,"*","vif",inf);  
   run_test("fifo_nrml_testcase");
   #500 $finish;
   end
endmodule   
