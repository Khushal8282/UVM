/*	
	typedef enum bit [1:0] {SINGLE,INCR,WRAP} burst_type_t;
	typedef enum bit [1:0] {IDLE,BUSY,NONSEQ,SEQ} trans_type_t;		//transfer type operation
	typedef enum bit {OKAY,ERROR} response_type_t;
*/

`include "enum_signal.sv"
class ahb_slave_sequence_item extends uvm_sequence_item;  

	//------------Variable Declaration and Size Allocation------------------//
	
	//enum declaration
    Htrans_type_t trans_type_e;   
	rand Hresp_t resp_type_e;
	Hburst_type_t burst_type_e;
	rand Hcontrol_signal_t rdwr_e;
	
	//AHB_SLAVE_I/P_SINGALES (byte transfer)
	bit [`AHB_SLAVE_SIZE-1:0]   no_of_bytes;						//2**size  or //byte in each transfer
	rand bit [`AHB_BURST_LENGTH-1:0] burst_len;         //burst length  
	bit [7:0] wstrb_q[$];
	bit Hsel;
	bit [2:0] Hsize;
	//rand bit [31:0] start_addr;  //for_future_use
	bit [`AHB_SLAVE_ADDR_WIDTH-1:0] Haddr_q[$];
	//rand bit [`AHB_SLAVE_DATA_WIDTH-1:0] Hwdata_q[$];   //for_future_use 
	
	//AHB_SLAVE_O/P_SIGNALES
	rand bit [`AHB_SLAVE_DATA_WIDTH-1:0] Hrdata_q[$];
	
	//constraints
	constraint HRDATA_Q_SIZE {Hrdata_q.size() == burst_len;}     //constraint for data size
	  													 //constraint for response signal
	
	//Factory registration and Built in method
	`uvm_object_utils_begin(ahb_slave_sequence_item)
		//field macro enum
		`uvm_field_enum( Htrans_type_t , trans_type_e , UVM_ALL_ON)
		`uvm_field_enum(Hresp_t , resp_type_e , UVM_ALL_ON)
		`uvm_field_enum(Hburst_type_t, burst_type_e , UVM_ALL_ON)

		//field macro integral
		`uvm_field_int(burst_len, UVM_ALL_ON)    //for_future_use
		//`uvm_field_int(start_addr , UVM_ALL_ON)    //for_future_use
		//`uvm_field_int(Hresp,UVM_ALL_ON)
	
		//field macro queue
		`uvm_field_queue_int(Haddr_q , UVM_ALL_ON | UVM_DEC)
		`uvm_field_queue_int(Hrdata_q , UVM_ALL_ON)
		`uvm_field_queue_int(wstrb_q , UVM_ALL_ON)
		//	`uvm_field_queue_int(Hwdata_q , UVM_ALL_ON)
	`uvm_object_utils_end

	//Constructor default
	function new (string name = "ahb_slave_sequence_item");
		super.new(name);
	endfunction
	
	//post randomization method
	function void post_randomize();
			
	endfunction			


endclass : ahb_slave_sequence_item
	
