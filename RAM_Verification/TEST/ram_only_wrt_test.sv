
class ram_only_wrt_test extends ram_base_test;
 
  `uvm_component_utils(ram_only_wrt_test)

  //ram_env env_h;

  ram_wrt_only_wseqs wseqs_h;
  ram_rd_only_rseqs rseqs_h;
  
  function new (string name = "ram_only_wrt_test", uvm_component parent=null);
	  super.new(name,parent);
   endfunction
     
  task run_phase (uvm_phase phase);
     phase.raise_objection(this);
	 fork
		begin
			wseqs_h = ram_wrt_only_wseqs::type_id::create("wseqs_h");
			wseqs_h.start(env_h.wagent_h.wseqr_h);
		end
		begin
			rseqs_h = ram_rd_only_rseqs::type_id::create("rseqs_h");
			rseqs_h.start(env_h.ragent_h.rseqr_h);	
		end 
     join	 
	 phase.drop_objection(this);
  endtask 
  
endclass