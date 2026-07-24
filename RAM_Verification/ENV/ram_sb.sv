class ram_sb extends uvm_scoreboard;

	`uvm_component_utils(ram_sb);
	
	ram_wtrans trans_h1;
	ram_rtrans trans_h2;
	
	uvm_tlm_analysis_fifo #(ram_wtrans) wr_an_fifoh;
	uvm_tlm_analysis_fifo #(ram_rtrans) rd_an_fifoh;
	
	function new (string name = "ram_sb", uvm_component parent);
		super.new(name,parent);
		wr_an_fifoh = new("wr_an_fifoh", this);
		rd_an_fifoh = new("rd_an_fifoh", this);
	endfunction
	
	task run_phase(uvm_phase phase);
		super.run_phase (phase);
		forever begin
			trans_h1 = new();
			trans_h2 = new();
			wr_an_fifoh.get(trans_h1);
			rd_an_fifoh.get(trans_h2);
			rf();
			check_data();
		end
	endtask
	
	task rf();
	if (trans_h1.wr_enb)
		begin
			trans_h1.mem[trans_h1.wr_addr] = trans_h1.wr_data;
		end
		
	if (trans_h2.rd_enb)
		begin
			trans_h1.exp_data = trans_h2.rd_data;
		end
	endtask
	
	task check_data();
	if (trans_h2.rd_data !== 0 )
		begin
			if (trans_h1.exp_data == trans_h2.rd_data)
			`uvm_info("ram_sb",$sformatf ("SUCCESS, ACT DATA = %0d, exp_data = %0d", trans_h2.rd_data, trans_h1.exp_data),UVM_LOW)
			else
			`uvm_error ("ERROE", "ACT DATA & EXP_DATA IS mismatch")
		end
		
	endtask
endclass