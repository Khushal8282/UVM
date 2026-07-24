



`ifndef FIFO_TRANS_SV 
`define FIFO_TRANS_SV 


class fifo_trans extends uvm_sequence_item;
    // write signals
    rand bit [`DATA_SIZE-1:0] wr_data;
    rand bit                  wr_enb;
    rand bit 		      rst_n;
    // read signals
    rand bit                  rd_enb;
         bit [`DATA_SIZE-1:0] rd_data;
         bit                  fifo_full, almost_full;
         bit                  fifo_empty,almost_empty;
    
   // counters
    static int write_count = 0;    	  
    static int read_count = 0;
    static int sim_read_count= 0;
    static int simu_write_count= 0;

   // Factory registration
   `uvm_object_utils_begin(fifo_trans)			
     `uvm_field_int(rst_n, UVM_ALL_ON| UVM_DEC)		
     `uvm_field_int(wr_enb, UVM_ALL_ON| UVM_DEC)	
     `uvm_field_int(wr_data, UVM_ALL_ON| UVM_DEC)	
     `uvm_field_int(rd_enb,   UVM_ALL_ON)				
     `uvm_field_int(rd_data,   UVM_ALL_ON)				
     `uvm_field_int(fifo_full,  UVM_ALL_ON)				
     `uvm_field_int(almost_full, UVM_ALL_ON)				
     `uvm_field_int(fifo_empty,   UVM_ALL_ON)				
     `uvm_field_int(almost_empty,  UVM_ALL_ON)		
     `uvm_field_int(write_count,    UVM_ALL_ON)	     
     `uvm_field_int(read_count,      UVM_ALL_ON)	     
   `uvm_object_utils_end
 

    constraint wr_en_c {soft wr_enb == 1'b0;}
    constraint rd_en_c {soft rd_enb == 1'b0;}
    constraint rst_n_c {soft rst_n == 1'b1;}

endclass

`endif
