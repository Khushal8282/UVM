class ram_rmon extends uvm_monitor;

  `uvm_component_utils(ram_rmon)
  
  ram_rtrans trans_h;
  
  uvm_analysis_port #(ram_rtrans) rd_an_port;
  
   virtual ram_if.RMON_MP vif;
   
   function new (string name = "ram_rmon", uvm_component parent=null);
	  super.new(name,parent);
	  rd_an_port = new("rd_an_port",this);
   endfunction
   
   function void build_phase(uvm_phase phase);
      super.build_phase(phase);
   endfunction
   
   task run_phase(uvm_phase phase);
     forever begin 
	   monitor();
	   rd_an_port.write(trans_h);
	   end
   endtask
   
   task monitor();
	  trans_h=new();
	  @(vif.rmon_cb);
	  trans_h.rd_enb = vif.rmon_cb.rd_enb;
      trans_h.rd_addr = vif.rmon_cb.rd_addr;
      trans_h.rd_data = vif.rmon_cb.rd_data;
      //$display("the rmon = %0d", vif.rmon_cb.rd_data);	  
      //ram_rtrans trans_h;
      //handle creation
      //wait for reset
	  // collect data //trans_h.raddr = vif.rdr_cb.raddr;
   endtask
   
endclass