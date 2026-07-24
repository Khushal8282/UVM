class axi_top_env extends uvm_env;
	`uvm_component_utils(axi_top_env)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	//AXI_MASTER_ENV 3 masters 
	//AXI_SLAVE_ENV   3 slaves 
	axi_master_usbenv usbenv;//usb_agent,usb_Sequencer, usb_driver(cobnected usb_interface), usb_monitor(connected usb interface), usb scoreboard, usb_coverage, usb_assertion(connected usb_interface)
	axi_master_pcieenv  pcieenv;
	axi_master_procenv  procenv;
	axi_slave_cacheenv  cacheenv;//cacahe_agent,cacahe_slave_driver(connected to cacahe interface)
	axi_slave_ddrenv    ddrenv;
	axi_slave_sramenv    sramenv;


	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		usbenv=axi_master_usbenv::type_id::create("usbenv",this);
		pcieenv=axi_master_pcieenv::type_id::create("pcieenv",this);
		procenv=axi_master_procenv::type_id::create("procenv",this);
		cacheenv=axi_slave_cacheenv::type_id::create("cacheenv",this);
		ddrenv=axi_slave_ddrenv::type_id::create("ddrenv",this);
		sramenv=axi_slave_sramenv::type_id::create("sramenv",this);
	endfunction 
endclass 
