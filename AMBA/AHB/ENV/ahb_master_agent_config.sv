class master_agent_config extends uvm_object;

//factory regristration
`uvm_object_utils(master_agent_config)

//virtual interface handle
virtual ahb_if vif;

//method overriding
function new (string name = "master_agent_config");
	super.new();
endfunction

endclass

