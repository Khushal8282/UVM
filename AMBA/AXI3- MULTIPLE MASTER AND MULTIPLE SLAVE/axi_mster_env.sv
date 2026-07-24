//USB MASTER
class axi_master_usbenv extends uvm_env;
	`uvm_component_utils(axi_master_usbenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	//we need to include master_agent   coverage & scorebaod
	usb_master_agent agent;
	usb_coverage     cov;
	usb_scoreboard    sco;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=usb_master_agent::type_id::create("agent",this);
		cov=usb_coverage::type_id::create("cov",this);
		sco=usb_scoreboard::type_id::create("sco",this);
	endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
	  //mon to cov
	  agent.mon.mon_tlm.connect(cov.analysis_export);
	  agent.mon.mon_tlm.connect(sco.sco_fifo.analysis_export);
    endfunction 	
endclass 


//PCIE_MASTER
class axi_master_pcieenv extends uvm_env;
	`uvm_component_utils(axi_master_pcieenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	//we need to include master_agent   coverage & scorebaod
	pcie_master_agent agent;
	pcie_coverage     cov;
	pcie_scoreboard    sco;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=pcie_master_agent::type_id::create("agent",this);
		cov=pcie_coverage::type_id::create("cov",this);
		sco=pcie_scoreboard::type_id::create("sco",this);
	endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
	  //mon to cov
	  agent.mon.mon_tlm.connect(cov.analysis_export);
	  agent.mon.mon_tlm.connect(sco.sco_fifo.analysis_export);
    endfunction 	
endclass 



//PROC MASTER 
class axi_master_procenv extends uvm_env;
	`uvm_component_utils(axi_master_procenv)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 

	//we need to include master_agent   coverage & scorebaod
	proc_master_agent agent;
	proc_coverage     cov;
	proc_scoreboard    sco;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		agent=proc_master_agent::type_id::create("agent",this);
		cov=proc_coverage::type_id::create("cov",this);
		sco=proc_scoreboard::type_id::create("sco",this);
	endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
	  //mon to cov
	  agent.mon.mon_tlm.connect(cov.analysis_export);
  agent.mon.mon_tlm.connect(sco.sco_fifo.analysis_export);
    endfunction 	
endclass 


