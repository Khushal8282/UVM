module ahb_top();
	
	import uvm_pkg::*;
	import ahb_pkg::*;
	
	`include "uvm_macros.svh"
	
	bit Hclk;
	
	ahb_if inf(Hclk);
	
	//DUT_INSTANTION
	
	always #10 Hclk  = ~Hclk;
	
	initial 
		begin
			uvm_config_db #(virtual ahb_if)::set(null,"*","vif",inf);
			run_test("ahb_base_test");
			#200;
			$finish;
		end

endmodule
