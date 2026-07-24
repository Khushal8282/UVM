class ahb_ref_model extends uvm_component;
	
	//factory regristration
	`uvm_component_utils(ahb_ref_model);

	//trans_class handle
	ahb_trans trans_h;
	

	uvm_tlm_analysis_fifo #(ahb_trans) master_ref_fifo;


	//refrence to sb
	//uvm_blocking_put_imp #(ahb_trans,ahb_ref_model) put_imp;

	//method overriding
	function new (string name = "ahb_ref_model",uvm_component parent=null);
		super.new(name,parent);
	//		master_ref_fifo = new("master_ref_fifo",this);
	//		put_imp = new("put_imp",this);
	endfunction

	task run_phase(uvm_phase phase);
		trans_h = new();




	endtask
	
	//task put(ahb_trans);


	//endtask


endclass
