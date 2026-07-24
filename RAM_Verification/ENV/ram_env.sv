
class ram_env extends uvm_env;

    `uvm_component_utils(ram_env)
	
	ram_wagent wagent_h;
	ram_ragent ragent_h;
	ram_sb sb;
   
   function new (string name = "ram_env", uvm_component parent=null);
	  super.new(name,parent);
   endfunction
   
   function void build_phase (uvm_phase phase);
     super.build_phase(phase);
	 wagent_h = ram_wagent::type_id::create("wagent_h",this);
	 ragent_h = ram_ragent::type_id::create("ragent_h",this);
	 sb = ram_sb::type_id::create("sb",this);
   endfunction
   
   function void connect_phase (uvm_phase phase);
	super.connect_phase(phase);
	wagent_h.wmon_h.wr_an_port.connect(sb.wr_an_fifoh.analysis_export);
	ragent_h.rmon_h.rd_an_port.connect(sb.rd_an_fifoh.analysis_export);
   endfunction
  
   
endclass