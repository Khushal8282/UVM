class ahb_agent extends uvm_agent;

	//factory registration
	`uvm_component_utils (ahb_agent);
	
	//declare handle
	ahb_slave_driver s_drv_h;
	ahb_slave_monitor s_mon_h;
	ahb_slave_seqr s_seqr_h;
	ahb_config config_h;
	
	//interface
	virtual ahb_if vif;
	
	//constructor default
	function new (string name = "ahb_agent" , uvm_component parent);
		super.new(name,parent);
	endfunction

	//build phase for slave agent
	function void build_phase (uvm_phase phase);
	
		//config db get method for configrable class
		if(!uvm_config_db #(ahb_config)::get(this,"","ahb_config",config_h))
			`uvm_fatal("TB CONFIG", "cannot get() config_h from uvm_config")
			
		super.build_phase(phase);
		s_mon_h = ahb_slave_monitor::type_id::create("s_mon_h",this);
		
		if(config_h.is_active == UVM_ACTIVE)
		begin			
		s_drv_h = ahb_slave_driver::type_id::create("s_drv_h",this);
		s_seqr_h = ahb_slave_seqr::type_id::create("s_seqr_h",this);
		end
	
		//CONFIG DB get
		if (!uvm_config_db#(virtual ahb_if)::get(this,"","vif", vif)) begin
        		`uvm_fatal("ahb_agent", "The virtual interface get failed")
		end 
	endfunction	: build_phase
	
	//connect phase for slave agent
	function void connect_phase (uvm_phase phase);
		super.connect_phase(phase);
		s_mon_h.req_port.connect(s_seqr_h.request_export);
		s_mon_h.vif = vif;
		s_drv_h.vif = vif;
		if(config_h.is_active == UVM_ACTIVE)begin
		s_drv_h.seq_item_port.connect(s_seqr_h.seq_item_export);
		end
	endfunction : connect_phase
	
endclass : ahb_agent	
	
