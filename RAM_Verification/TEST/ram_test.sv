
class ram_only_rd_test extends ram_base_test;
 
  `uvm_component_utils(ram_only_rd_test)

  //ram_env env_h;

  //ram_wrt_only_wseqs wseqs_h;
    ram_rd_only_rseqs rseqs_h;
  
  function new (string name = "ram_only_rd_test", uvm_component parent=null);
	  super.new(name,parent);
   endfunction
   
  function void build_phase (uvm_phase phase);
     super.build_phase(phase);
	 //env_h = ram_env::type_id::create("env_h",this);
	 //wseqs_h = ram_wrt_only_wseqs::type_id::create("wseqs_h",this);
	 rseqs_h = ram_rd_only_rseqs::type_id::create("rseqs_h",this);
	 	 //creates sequences
   endfunction
  
  task run_phase (uvm_phase phase);
     phase.raise_objection(this);
	 fork
    // wseqs_h.start(env_h.wagent_h.wseqr_h);
     rseqs_h.start(env_h.ragent_h.rseqr_h);	
     join	 
	 phase.drop_objection(this);
  endtask
  
endclass