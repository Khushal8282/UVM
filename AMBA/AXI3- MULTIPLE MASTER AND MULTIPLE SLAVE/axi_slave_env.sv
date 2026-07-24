class axi_slave_cacheenv extends uvm_env;
	`uvm_component_utils(axi_slave_cacheenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	cache_slave_agent agent;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=cache_slave_agent::type_id::create("agent",this);
	endfunction 


endclass


class axi_slave_ddrenv extends uvm_env;
	`uvm_component_utils(axi_slave_ddrenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	ddr_slave_agent agent;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=ddr_slave_agent::type_id::create("agent",this);
	endfunction 


endclass


class axi_slave_sramenv extends uvm_env;
	`uvm_component_utils(axi_slave_sramenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	sram_slave_agent agent;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=sram_slave_agent::type_id::create("agent",this);
	endfunction 


endclass
