class ahb_sb extends uvm_scoreboard;

	//factory registration
	`uvm_component_utils (ahb_sb);
	
	//declare handle
	ahb_slave_sequence_item trans_h;
	
	//analysis port for sb
	uvm_tlm_analysis_fifo #(ahb_slave_sequence_item) s_sb_fifoh;
	
	//constructor default
	function new(string name = "ahb_sb",uvm_component parent);
		super.new(name,parent);
		s_sb_fifoh = new("s_sb_fifoh",this);
	endfunction
	
	//create build phase for SB
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		trans_h = ahb_slave_sequence_item::type_id::create("trans_h",this);
	endfunction	

	//run phase
	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		begin
		trans_h = new();
		s_sb_fifoh.get(trans_h);
		reference_model();
		check_data();
		end
	endtask

	//reference model
	task reference_model();
	
	endtask : reference_model
	
	//check data
	task check_data();
	
	endtask : check_data
	
endclass : ahb_sb	
			
