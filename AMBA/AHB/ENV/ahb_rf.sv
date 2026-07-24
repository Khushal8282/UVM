class ahb_slave_seqs extends uvm_sequence #(ahb_slave_sequence_item);

	//factory registration
	`uvm_object_utils (ahb_slave_seqs);
	`uvm_declare_p_sequencer(ahb_slave_seqr)    //pointing to seqr
	
	//declare handle
	ahb_slave_sequence_item trans_h;
	
	//constructor default
	function new (string name = "ahb_slave_seqs");
		super.new(name);
	endfunction	

	
	//
	task body();
		super.body();
		trans_h = ahb_slave_sequence_item::type_id::create("trans_h");
		
		if(!$cast(p_sequencer , m_sequencer))
				`uvm_error ("ERROR","CASTING FAILED")
		
		begin
		repeat(1)begin
		p_sequencer.req_fifo.get(trans_h);
		trans_h.print();
		end
			`uvm_do_with (trans_h, {read_write_e == WRITE;
															start_addr == 16'haaaa;
															no_of_bytes == 4;
															burst_len ==8;});
	end
	endtask	: body
	
endclass : ahb_slave_seqs	




//create handle
	/* 	trans_h = ahb_slave_sequence_item::type_id::create("trans_h");
		start_item(trans_h);
		assert(trans_h.randomize());
 		finish_item(trans_h);
    */