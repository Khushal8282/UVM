//USB AGENT 
class usb_master_agent extends uvm_agent;
	`uvm_component_utils(usb_master_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

//	is_active=UVM_PASSIVE;

	usb_sequencer       seqr;
	usb_master_driver   mdrv;
	usb_monitor         mon;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		seqr=usb_sequencer::type_id::create("seqr",this);
		mdrv=usb_master_driver::type_id::create("mdrv",this);
		mon=usb_monitor::type_id::create("mon",this);
	endfunction 
	function void connect_phase(uvm_phase phase);
	       super.connect_phase(phase);
	       //port to imp
          mdrv.seq_item_port.connect(seqr.seq_item_export);
        endfunction 		  
endclass

//PCIE AGENT 
class pcie_master_agent extends uvm_agent;
	`uvm_component_utils(pcie_master_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

//	is_active=UVM_PASSIVE;

	pcie_sequencer       seqr;
	pcie_master_driver   mdrv;
	pcie_monitor         mon;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		seqr=pcie_sequencer::type_id::create("seqr",this);
		mdrv=pcie_master_driver::type_id::create("mdrv",this);
		mon=pcie_monitor::type_id::create("mon",this);
	endfunction 
	function void connect_phase(uvm_phase phase);
	       super.connect_phase(phase);
	       //port to imp
          mdrv.seq_item_port.connect(seqr.seq_item_export);
        endfunction 		  
endclass

//PROC AGENT 
class proc_master_agent extends uvm_agent;
	`uvm_component_utils(proc_master_agent)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

//	is_active=UVM_PASSIVE;

	proc_sequencer       seqr;
	proc_master_driver   mdrv;
	proc_monitor         mon;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		seqr=proc_sequencer::type_id::create("seqr",this);
		mdrv=proc_master_driver::type_id::create("mdrv",this);
		mon=proc_monitor::type_id::create("mon",this);
	endfunction 
	function void connect_phase(uvm_phase phase);
	       super.connect_phase(phase);
	       //port to imp
          mdrv.seq_item_port.connect(seqr.seq_item_export);
        endfunction 		  
endclass 
