
class ahb_slave_base_seqs extends uvm_sequence#(ahb_slave_sequence_item);

	//factory registration
	`uvm_object_utils(ahb_slave_base_seqs)
	`uvm_declare_p_sequencer(ahb_slave_seqr)    //pointing to seqr
	
	//declare handle
	ahb_slave_sequence_item m_collect;
	
	//constructor default 
	function new (string name = "ahb_slave_base_seqs");
		super.new(name);
	endfunction	

	task body();
		if(!$cast(p_sequencer,m_sequencer))
			`uvm_error("ERROR","CASTING FAILED")	
		begin
			repeat(1) begin
				p_sequencer.request_fifo.get(m_collect);
				//m_collect.print();
			end
		`uvm_do_with (req, {resp_type_e == OKAY;
												burst_len == m_collect.burst_len;});
			//req.print();
		end
		
	endtask	: body
	
endclass : ahb_slave_base_seqs	