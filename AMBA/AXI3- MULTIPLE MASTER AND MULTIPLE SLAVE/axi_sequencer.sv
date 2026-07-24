//usb
class usb_sequencer extends uvm_sequencer#(axi_tx);
	`uvm_component_utils(usb_sequencer)
	function new(string name="",uvm_component parent=null);
		super.new(name,parent);
	endfunction 
endclass

//pcie
class pcie_sequencer extends uvm_sequencer#(axi_tx);
	`uvm_component_utils(pcie_sequencer)
	function new(string name="",uvm_component parent=null);
		super.new(name,parent);
	endfunction 
endclass

//proc
class proc_sequencer extends uvm_sequencer#(axi_tx);
	`uvm_component_utils(proc_sequencer)
	function new(string name="",uvm_component parent=null);
		super.new(name,parent);
	endfunction 
endclass







	//dont go tlm creation 
	//put and get methods implementation becuse all present inside
	//uvm_sequencer

//axi sequencer block comcplted course end also we didint modify anything 
//
//sequencer is mainly use get the request from sequence then send to driver
//then get back respose from driver then send to sequence 
//
//what is the need of sequncer directly we can connect sequence to driver
//possible or not?


//when 2 sequence try to comunicate same driver, in that without sequencer block,
//driver can't deside which sequence request recived first 


//with sequencer block, sequencer will deside either which sequence request
//need to send first to driver with thw help of aribitartion cocnepts 

//sequence directly comminicate to driver not possible. 
//
//seq.start(sqr)//m sequencer
 
