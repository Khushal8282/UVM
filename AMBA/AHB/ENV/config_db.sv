 class ahb_config extends uvm_object;

	//factory registration
	`uvm_object_utils (ahb_config);

	//virtual interface
	virtual ahb_if vif;

	//configration parameter
	uvm_active_passive_enum is_active = UVM_ACTIVE;

	//constructor default
	function new (string name = "ahb_config");
		super.new(name);
	endfunction

endclass : ahb_config
 