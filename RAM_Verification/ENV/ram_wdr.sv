class ram_wdr extends uvm_driver #(ram_wtrans);

   `uvm_component_utils(ram_wdr)
  
   virtual ram_if.WDR_MP vif;
    
   function new (string name = "ram_wdr", uvm_component parent=null); 
       super.new(name,parent);
   endfunction
   
   task reset();
	begin
		vif.wdr_cb.rst <= 1;
		#10;
		vif.wdr_cb.rst <= 0;
	end
   endtask

   task run_phase(uvm_phase phase);
     forever begin
	   seq_item_port.get_next_item(req);
	   send_to_dut(req);
	   seq_item_port.item_done();
	   @vif.wdr_cb;
	 end
   endtask
   
   task send_to_dut(ram_wtrans req);
   //reset wait
   reset();
  
   //signal drive
//@(vif.wdr_cb);   
   vif.wdr_cb.rst <= req.rst;
   vif.wdr_cb.wr_enb <= req.wr_enb;
   vif.wdr_cb.wr_addr <= req.wr_addr;
   vif.wdr_cb.wr_data <= req.wr_data;
  // $display("the wr_data = %0d",vif.wdr_cb.wr_data);
   endtask
   
endclass