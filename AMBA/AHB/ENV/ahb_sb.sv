class ahb_score_bord extends uvm_scoreboard;

//factory regirstration 
`uvm_component_utils(ahb_score_bord);

//trans class handle
ahb_trans trans_h;

//master monitor to sb analysis connection
uvm_tlm_analysis_fifo #(ahb_trans)master_sb_fifo;


//tlm sb to rf model connection
uvm_blocking_put_port #(ahb_trans) put_port;

//method overriding
function new(string name = "fifo_sb",uvm_component parent=null);
	super.new(name,parent);
		master_sb_fifo = new("master_sb_fifo",this);
		put_port = new("put_port",this);
endfunction


//run_phase 
task run_phase(uvm_phase phase);
	begin
	
	
	end
	
endtask

endclass

