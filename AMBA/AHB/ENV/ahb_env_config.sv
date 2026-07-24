class ahb_env_config extends uvm_object;

//factory regirstration
`uvm_object_utils(ahb_env_config);


//configural agent handle
master_agent_config master_cfg;

virtual ahb_if vif;


//method overriding 
function new(string name = "ahb_env_config");
	super.new();
endfunction

endclass



