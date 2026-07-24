//`ifndef RAM_WMON_SV
//`define RAM_WMON_SV

class ram_wmon extends uvm_monitor;

  `uvm_component_utils(ram_wmon)
  
  ram_wtrans trans_h;
  
  uvm_analysis_port #(ram_wtrans) wr_an_port;
  
   virtual ram_if.WMON_MP vif;
   
   function new (string name = "ram_wmon", uvm_component parent=null);
	  super.new(name,parent);
	  wr_an_port = new("wr_an_port",this);
   endfunction

   task run_phase(uvm_phase phase);
     forever begin
	   monitor();
	   wr_an_port.write(trans_h);
	   @(vif.wmon_cb);
	   end
   endtask
   
   task monitor();
		trans_h = new();
		@(vif.wmon_cb);
    	trans_h.rst = vif.wmon_cb.rst;
		trans_h.wr_enb = vif.wmon_cb.wr_enb;
		trans_h.wr_addr = vif.wmon_cb.wr_addr;
		trans_h.wr_data = vif.wmon_cb.wr_data;
		//$display ("the wmon = %0d", vif.wmon_cb.wr_data);
      //ram_wtrans trans_h;
      //handle creation
     //wait for reset
	 // collect data //trans_h.waddr = vif.wdr_cb.waddr;
   endtask
   
endclass

//`endif