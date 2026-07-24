class master_agent extends uvm_agent;

//factory regirstration
`uvm_component_utils(master_agent)

virtual ahb_if vif;


//monitor and driver and seqr handle

master_drv mdvr_h;
master_mon mmon_h;
ahb_m_seqr mseqr_h;

//config object handle
//ahb_master_config cfg_h;
ahb_config cfg_h;

//method overriding
function new (string name = "master_agent" , uvm_component parent=null);
	super.new(name,parent);
endfunction

//build_phase (create handle)
function void build_phase(uvm_phase phase);
	super.build_phase(phase);

		if(!uvm_config_db#(ahb_config)::get(this,"","ahb_config",cfg_h))
		//config database::get
			`uvm_fatal("AHB_MASTER_AGENT", "THE VIRTUAL INTERFACE GET FAILED");
	
			if(!uvm_config_db#(virtual ahb_if)::get(this,"","vif",vif))
		//config database::get
			`uvm_fatal("AHB_MASTER_AGENT", "THE VIRTUAL INTERFACE GET FAILED");
		





			mmon_h =master_mon ::type_id::create("mmon_h",this);
			
			//if (cfg_h.is_active == UVM_ACTIVE)
					mdvr_h = master_drv::type_id::create("mdvr_h",this);
					mseqr_h = ahb_m_seqr::type_id::create("mseqr_h",this);
endfunction


//connect phase for connection
function void connect_phase (uvm_phase phase);

	if(is_active == UVM_ACTIVE)
	begin	
	 mdvr_h.seq_item_port.connect(mseqr_h.seq_item_export);
       	// mdrv_h.vif = vif;
	 mmon_h.vif = vif;
       end
       

//	mdvr_h.seq_item_port.connect(mseqr_h.seq_item_export);
endfunction

endclass











