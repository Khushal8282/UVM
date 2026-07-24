class ahb_config extends uvm_object;

`uvm_object_utils(ahb_config);

virtual ahb_if vif;

uvm_active_passive_enum is_active = UVM_ACTIVE;

bit score_bord = 0;
bit has_functional_coverage = 0;

function new(string name = "ahb_config");
	super.new();
endfunction

endclass
