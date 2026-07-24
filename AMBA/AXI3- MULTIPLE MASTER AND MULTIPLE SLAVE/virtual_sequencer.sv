
//include multiple sequencers 
class top_sequencer extends uvm_sequencer#(axi_tx);
	`uvm_component_utils(top_sequencer);
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
	//we need to include all 3 sequencers 
	usb_sequencer usbsqr;
	pcie_sequencer pciesqr;
	proc_sequencer procsqr;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		usbsqr=usb_sequencer::type_id::create("usbsqr",this);
		pciesqr=pcie_sequencer::type_id::create("pciesqr",this);
		procsqr=proc_sequencer::type_id::create("procsqr",this);
	endfunction 
endclass


