

`ifndef FIFO_ENV_SV
`define FIFO_ENV_SV
	
class fifo_env extends uvm_env;

   // Factory registration 	
   `uvm_component_utils(fifo_env)
   
   // class instance 
   fifo_sb sb_h;
   fifo_agent agent_h;

   // new : constructor
   function new(string name="fifo_env",uvm_component parent);
     super.new(name,parent);
   endfunction :new

   function void build_phase (uvm_phase phase);
     super.build_phase(phase);
     sb_h   = fifo_sb::type_id::create("sb_h",this);
     agent_h= fifo_agent::type_id::create("agent_h",this);
   endfunction :build_phase	   

   function void connect_phase(uvm_phase phase);
     agent_h.mon_h.mon_2_sb_port.connect(sb_h.mon_2_sb_export);
   endfunction :connect_phase	   

endclass

`endif
