//import uvm_pkg::*;
//`include "uvm_macros.svh"
`include "enum_signal.sv"

class ahb_trans extends uvm_sequence_item;

	//enum variable declaration 
	rand Hcontrol_signal_t rdwr_e;  
	//rand ahb_trans_type_t trans_e;
	rand Hburst_type_t burst_type_e;


	//varaiable declartion
	rand bit [`AHB_MSTR_ADDR-1:0] start_addr;     //starting address
	rand bit [`AHB_MSTR_DATA-1:0] Hwdata_q [$];   //hwrite data queue array
	rand bit [`BYTES-1:0] no_of_bytes; 


   
  
	rand bit [`BURST_LEN-1:0] burst_len;    //burst_length declaration
	rand bit [`AHB_MSTR_ADDR-1:0] Haddr;
	rand bit [31:0] Hwdata;
	//bit [31:0] H_rdata;
	bit [`AHB_MSTR_ADDR-1:0] Haddr_q[$];      // haddr queue array
	bit [`AHB_MSTR_DATA-1:0] Hrdata_q [$];                // hrdata queue array
  

	//factory registration
		`uvm_object_utils_begin(ahb_trans)
		`uvm_field_enum(Hcontrol_signal_t ,rdwr_e, UVM_ALL_ON)
		`uvm_field_enum(Hburst_type_t ,burst_type_e, UVM_ALL_ON)
		`uvm_field_int(no_of_bytes,UVM_ALL_ON | UVM_DEC)
		`uvm_field_int(burst_len,UVM_ALL_ON | UVM_DEC)
		`uvm_field_int(start_addr, UVM_ALL_ON | UVM_DEC)
		`uvm_field_queue_int(Haddr_q, UVM_ALL_ON | UVM_DEC)
		`uvm_field_queue_int(Hwdata_q, UVM_ALL_ON | UVM_DEC)
		`uvm_field_queue_int(Hrdata_q, UVM_ALL_ON | UVM_DEC)
		`uvm_object_utils_end



	//for burst_type selection constraint
     constraint A_1 { solve burst_type_e before burst_len;
                      if (burst_type_e == FIXED) burst_len inside {1};
		      else if (burst_type_e == INCR)  burst_len inside {1,4,8,16};
		      else if (burst_type_e == WRAP)  burst_len inside {4,8,16};}
     


	//Q-array size 		    
     constraint A_2 {  Hwdata_q.size() == burst_len ; }
	
	//W-data constraint
     constraint A_6 {  foreach ( Hwdata_q[i]) { Hwdata_q[i] <250;}} 



	//for post Randomize 
      function void post_randomize();
	  
        int total_bytes;
		bit [`AHB_MSTR_ADDR-1:0] aligned_addr;                //aligned address
        bit [`AHB_MSTR_ADDR-1:0] lower_wrap_boundary; 
        bit [`AHB_MSTR_ADDR-1:0] upper_wrap_boundary;

	
		//Burst_calculation equection
		total_bytes = burst_len * no_of_bytes;
		aligned_addr = (start_addr - (start_addr %  no_of_bytes)); 
		lower_wrap_boundary = ( aligned_addr/total_bytes)*total_bytes;
		upper_wrap_boundary = lower_wrap_boundary + total_bytes;
		//
		
		
        Haddr = aligned_addr;	//allocate the first_addr
        Haddr_q.push_back(Haddr);	//push_addr in Q_array
		 
		//INCR and WRAP TYPE
		
        repeat (burst_len - 1) begin
          Haddr = Haddr + no_of_bytes;		
			if ((burst_type_e == WRAP) && (Haddr == upper_wrap_boundary))    // for  WRAP_TYPE
				Haddr = lower_wrap_boundary;
				Haddr_q.push_back(Haddr);   // 
        end
		
		
	

	
    endfunction



			   

	
endclass





