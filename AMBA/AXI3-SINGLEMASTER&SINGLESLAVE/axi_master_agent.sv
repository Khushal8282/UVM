class axi_master_agent extends uvm_agent;
	`uvm_component_utils(axi_master_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

//	is_active=UVM_PASSIVE;

	//AXI_SEQUENCER, AXI_DRIVER , AXI_MONITOR
	axi_sequencer       seqr;
	axi_master_driver   mdrv;
	axi_monitor         mon;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	//	if(get_is_active==UVM_ACTIVE)begin
		seqr=axi_sequencer::type_id::create("seqr",this);
		mdrv=axi_master_driver::type_id::create("mdrv",this);
		// end
		mon=axi_monitor::type_id::create("mon",this);
	endfunction 
	//we need to connect seqauencer to driver 
	//mon to sco
	//mon cov
	function void connect_phase(uvm_phase phase);
	       super.connect_phase(phase);
	       //port to imp
          mdrv.seq_item_port.connect(seqr.seq_item_export);
        endfunction 		  
endclass 
