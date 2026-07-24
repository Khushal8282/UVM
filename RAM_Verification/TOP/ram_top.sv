
module ram_top();

     import uvm_pkg::*;
      import ram_pkg::*;
   `include "uvm_macros.svh"

  bit clk;
  
  ram_if inf(clk);
  ram DUT (.clk(clk),
           .rst(inf.rst),
		   .wr_enb(inf.wr_enb),
		   .wr_addr(inf.wr_addr),
		   .wr_data(inf.wr_data),
		   .rd_enb(inf.rd_enb),
		   .rd_addr(inf.rd_addr),
		   .rd_data(inf.rd_data));
  
  //dut instantiation
   //(.wr_addr(vif.wr_addr)
  
  always
   #5 clk = ~clk;
   
   initial begin
	 uvm_config_db #(virtual ram_if)::set(null,"*","vif",inf);
     run_test("ram_only_rd_test");
   end
   
endmodule