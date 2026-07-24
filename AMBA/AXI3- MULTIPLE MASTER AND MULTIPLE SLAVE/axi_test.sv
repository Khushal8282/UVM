class axi_base_test extends uvm_test;
	//factory registation 
	`uvm_component_utils(axi_base_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//we are including env 
	axi_top_env    top_env;//handel creation 
	    

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		//object creation 
		top_env=axi_top_env::type_id::create("top_env",this);
		 //handel creation of sequence 
	    //object creation of sequece 

	endfunction

endclass 

/*
//single wr and rd 
class axi_single_wr_rd_test extends axi_base_test;
	`uvm_component_utils(axi_single_wr_rd_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_single_wr_rd_sequence   single_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		single_seq=axi_single_wr_rd_sequence::type_id::create("single_seq");
		phase.raise_objection(this);
		single_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass 



//multiple wr and rd 
class axi_multiple_wr_rd_test extends axi_base_test;
	`uvm_component_utils(axi_multiple_wr_rd_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_sequence   multiple_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		multiple_seq=axi_multiple_wr_rd_sequence::type_id::create("multiple_seq");
		phase.raise_objection(this);
		multiple_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass 


//multiple wr and rd 
class axi_multiple_wr_rd_write_then_read_test extends axi_base_test;
	`uvm_component_utils(axi_multiple_wr_rd_write_then_read_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_sequence_write_then_read   multiple_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		multiple_seq=axi_multiple_wr_rd_sequence_write_then_read::type_id::create("multiple_seq");
		phase.raise_objection(this);
		multiple_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass


//when we run this test we need to pluasrags +OUT_OF_ORDER_EN=1 need to make
//then only this transaction possible 
class out_of_order_test extends axi_base_test;
	`uvm_component_utils(out_of_order_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	out_of_order_seq   out_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		out_seq=out_of_order_seq::type_id::create("out_seq");
		phase.raise_objection(this);
		out_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass

//when we need to run this test, need to add +OVERLAPING_EN=1 then only
//overlping transaction possible 
class overlaping_test extends axi_base_test;
	`uvm_component_utils(overlaping_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	overlaping_seq   over_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		over_seq=overlaping_seq::type_id::create("over_seq");
		phase.raise_objection(this);
		over_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass


class multiple_wr_rd_wrap_test extends axi_base_test;
	`uvm_component_utils(multiple_wr_rd_wrap_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_wrap_sequence   wrap_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		wrap_seq=axi_multiple_wr_rd_wrap_sequence::type_id::create("wrap_seq");
		phase.raise_objection(this);
		wrap_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass


class multiple_wr_rd_wrap_other_than_2_4_8_16_beats_test extends axi_base_test;
	`uvm_component_utils(multiple_wr_rd_wrap_other_than_2_4_8_16_beats_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
          axi_multiple_wr_rd_wrap_other_than_2_4_8_16_beats_sequences   wrap_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		wrap_seq=axi_multiple_wr_rd_wrap_other_than_2_4_8_16_beats_sequences::type_id::create("wrap_seq");
		phase.raise_objection(this);
		wrap_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass

class multiple_wr_rd_wrap_unaligned_test extends axi_base_test;
	`uvm_component_utils(multiple_wr_rd_wrap_unaligned_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_wrap_un_aligned_sequence   wrap_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		wrap_seq=axi_multiple_wr_rd_wrap_un_aligned_sequence::type_id::create("wrap_seq");
		phase.raise_objection(this);
		wrap_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass



//fixed test
class multiple_wr_rd_fixed_test extends axi_base_test;
	`uvm_component_utils(multiple_wr_rd_fixed_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_fixed_sequence   fixed_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		fixed_seq=axi_multiple_wr_rd_fixed_sequence::type_id::create("fixed_seq");
		phase.raise_objection(this);
		fixed_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass



class multiple_wr_rd_fixed_without_addr_test extends axi_base_test;
	`uvm_component_utils(multiple_wr_rd_fixed_without_addr_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	axi_multiple_wr_rd_fixed_without_addr_sequence   fixed_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		fixed_seq=axi_multiple_wr_rd_fixed_without_addr_sequence::type_id::create("fixed_seq");
		phase.raise_objection(this);
		fixed_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass

class same_address_back_to_back_fixed_test extends axi_base_test;

`uvm_component_utils(same_address_back_to_back_fixed_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	same_address_back_to_back_fixed_sequence   fixed_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		fixed_seq=same_address_back_to_back_fixed_sequence::type_id::create("fixed_seq");
		phase.raise_objection(this);
		fixed_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass



class same_address_back_to_back_incr_test extends axi_base_test;

`uvm_component_utils(same_address_back_to_back_incr_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	same_address_back_to_back_incr_sequence   incr_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		incr_seq=same_address_back_to_back_incr_sequence::type_id::create("incr_seq");
		phase.raise_objection(this);
		incr_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask

endclass




class same_address_wr_then_rd_incr_test extends axi_base_test;

`uvm_component_utils(same_address_wr_then_rd_incr_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	same_address_wr_then_rd_incr_sequence   incr_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		incr_seq=same_address_wr_then_rd_incr_sequence::type_id::create("incr_seq");
		phase.raise_objection(this);
		incr_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask
endclass

//axi_multiple_wr_rd_incr_wrap_fix_seq

class axi_incr_wrap_fix_test extends axi_base_test;

`uvm_component_utils(axi_incr_wrap_fix_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	  axi_multiple_wr_rd_incr_wrap_fix_seq incr_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		incr_seq=axi_multiple_wr_rd_incr_wrap_fix_seq::type_id::create("incr_seq");
		phase.raise_objection(this);
		incr_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask
endclass

//axi write paralel read test
//axi_wr_parallel_rd_seq
class axi_wr_parallel_rd_test extends axi_base_test;

`uvm_component_utils(axi_wr_parallel_rd_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	  axi_wr_parallel_rd_seq incr_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		incr_seq=axi_wr_parallel_rd_seq::type_id::create("incr_seq");
		phase.raise_objection(this);
		incr_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask
endclass


class axi_coverage_test extends axi_base_test;

`uvm_component_utils(axi_coverage_test)
        //memeory allocation 
	function new(string name="",uvm_component parent);
		super.new(name,parent);
	endfunction 

	//1.handel creation o single_wr_Rd_sequence
	  axi_coverage_seq incr_seq;

	task run_phase(uvm_phase phase);
		super.run_phase(phase);

		incr_seq=axi_coverage_seq::type_id::create("incr_seq");
		phase.raise_objection(this);
		incr_seq.start(top_env.menv.agent.seqr);
		phase.drop_objection(this);
	endtask
endclass*/



class top_test extends axi_base_test;
	`uvm_component_utils(top_test)
	function new(string name="",uvm_component parent=null);
		super.new(name,parent);
	endfunction 
	//step1 need to include virtual sequencer 
	top_sequencer sqr;
	int a;

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		sqr=top_sequencer::type_id::create("sqr",this);
		//we need to include virtual  seuence 
		uvm_config_db#(uvm_object_wrapper)::set(this,"sqr.main_phase","default_sequence",top_sequence::type_id::get());
        endfunction

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		//pointing from virtual sequencer sequencers to normal
		//sequencers 
		sqr.usbsqr=top_env.usbenv.agent.seqr;
		sqr.pciesqr=top_env.pcieenv.agent.seqr;
		sqr.procsqr=top_env.procenv.agent.seqr;
	endfunction

//task run_phase(uvm_phase phase);
//	phase.raise_objection(this);
//	#1000;
//	phase.drop_objection(this);
//endtask	

task main_phase(uvm_phase phase);
     uvm_objection objection;
     super.main_phase(phase);

     objection=phase.get_objection();
     
     objection.set_drain_time(this,100ns);
   endtask
endclass








//sequencer 5
//driver    6
//env       7
//
//chid_env    8



//diffrent bw with null and without null uvm_component 
