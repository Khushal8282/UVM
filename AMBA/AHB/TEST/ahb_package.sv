//parameter
`include "ahb_param.sv"

package ahb_pkg;
	import uvm_pkg::*;
	
	`include "uvm_macros.svh"
	
	//enum_signal
	`include "enum_signal.sv"
	
	//config db
		//master
		//`include "ahb_config.sv"
		//slave
		`include "config_db.sv"

	
	//trans
		//master
		`include "ahb_master_trans.sv"
		//slave
		`include "ahb_slave_sequence_item.sv"

	
	//driver
		//master
		`include "ahb_master_driver.sv"
		//salve
		`include "ahb_slave_driver.sv"

	
	//sequencer
		//master
		`include "ahb_master_seqr.sv"
		//slave
		`include "ahb_slave_seqr.sv"

	
	//monitor
		//master
		`include "ahb_monitor.sv"
		//slave
		`include "ahb_slave_monitor.sv"

	//agent
		//master
		`include "ahb_master_agent.sv"
		//salve
		`include "ahb_slave_agent.sv"

	//sequences
		//master
		`include "ahb_master_seqs.sv"
		`include "ahb_master_seqs1.sv"
		//slave
		`include "ahb_slave_sequence.sv"


	
	//score_bord
	`include "ahb_sb.sv"
	
	//refrence_model
	`include "ahb_refrence.sv"
	
	//env
	`include "ahb_env.sv"
	
	//test
	`include "ahb_base_test.sv"
	
	
endpackage
