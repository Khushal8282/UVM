class ahb_env extends uvm_env;

//factory regristration 
`uvm_component_utils(ahb_env)

//all member handle
master_agent m_agent_h;  //master
ahb_agent s_agent_h;  //slave


//method overriding
function new (string name = "ahb_env",uvm_component parent=null);
	super.new(name,parent);
endfunction

//build phase
function void build_phase(uvm_phase phase);
	super.build_phase(phase);
		m_agent_h = master_agent::type_id::create("m_agent_h",this);
		s_agent_h = ahb_agent::type_id::create("s_agent_h",this);
endfunction


//connect_phase
function void connect_phase(uvm_phase phase);
	super.connect_phase(phase);
		//master to sb and rf connection
		
		//sb connect ro rf
		
		
endfunction

endclass

		
	