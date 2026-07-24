class cache_slave_agent extends uvm_agent;
	`uvm_component_utils(cache_slave_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
     
	   //AXI SLAVE DRIVER 
	   cache_slave_driver    sdrv;

	   function void build_phase(uvm_phase phase);
		   super.build_phase(phase);
		   sdrv=cache_slave_driver::type_id::create("sdrv",this);
	   endfunction 
endclass



class ddr_slave_agent extends uvm_agent;
	`uvm_component_utils(ddr_slave_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
     
	   //AXI SLAVE DRIVER 
	   ddr_slave_driver    sdrv;

	   function void build_phase(uvm_phase phase);
		   super.build_phase(phase);
		   sdrv=ddr_slave_driver::type_id::create("sdrv",this);
	   endfunction 
endclass


class sram_slave_agent extends uvm_agent;
	`uvm_component_utils(sram_slave_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
     
	   //AXI SLAVE DRIVER 
	   sram_slave_driver    sdrv;

	   function void build_phase(uvm_phase phase);
		   super.build_phase(phase);
		   sdrv=sram_slave_driver::type_id::create("sdrv",this);
	   endfunction 
endclass
