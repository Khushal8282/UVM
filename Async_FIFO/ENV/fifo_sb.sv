

`ifndef FIFO_SB_SV
`define FIFO_SB_SV

class fifo_sb extends uvm_scoreboard;
 
     `uvm_component_utils(fifo_sb)						     // factory registration
      uvm_analysis_imp #(fifo_trans,fifo_sb) mon_2_sb_export;			     // analysis implication port for connection btw monitor and scoreboard
      fifo_trans trans_sb_h;							
      
      virtual fifo_inf vif;							     // virtual interface

      // exp_fifo components  
      // exp_fifo for reference modelling and exp_data for comparing
 	 bit [`DATA_SIZE-1:0] exp_data;
	 bit [`DATA_SIZE-1:0] exp_fifo [$];
	 bit [`DATA_SIZE-1:0] act_queue[$];

      
      function new(string name="fifo_sb",uvm_component parent);			     // constructor new	
	 super.new(name,parent);
	 trans_sb_h = new();
      endfunction : new

      function void build_phase(uvm_phase phase);
	 super.build_phase(phase);
         mon_2_sb_export = new("mon_2_sb_export",this);
	 
         if(!uvm_config_db#(virtual fifo_inf)::get(this,"","vif",vif)) begin	     // from this we have the access of virtual interface 	
           `uvm_fatal("SCOREBOARD","VIRTUAL interface not passed");
   	    end
      endfunction : build_phase
     
      task run_phase(uvm_phase phase);	
         forever begin
	   predict_exp_data();
   	   compare();		   
	   act_queue.delete;
         end
      endtask :run_phase	   
	      

      //THis task generate expected data for comparision
      task predict_exp_data();
	 //read expected data      
         if (trans_sb_h.rd_enb && exp_fifo.size !=1'b0) begin			     // fifo must not be empty	
	   exp_data = exp_fifo.pop_front; 	 
          // $display("EXP_DATA =%0d",exp_data);
           end	
	 
	 //write expected data in expected fifo 
	 if (trans_sb_h.wr_enb && exp_fifo.size !=`DATA_SIZE) begin 		     // fifo must be not full 		
           exp_fifo.push_back(trans_sb_h.wr_data);
	   end

	 $display("EXP_fifo=%p",exp_fifo);	 
      endtask :predict_exp_data


      // This task is for comparision between expected data and actual data
      // coming from monitor
      task compare();
	   wait(act_queue.size !=1'b0);
         
	 if ( trans_sb_h.rd_data == exp_data) begin
	  `uvm_info("SCOREBOARD",$sformatf("=============PASS============\nrd_data=%0d\nexp_data=%0d",trans_sb_h.rd_data,exp_data),UVM_LOW);
 	   end 
	 else begin
	  `uvm_info("SCOREBOARD",$sformatf("=============FAIL============\nrd_data=%0d\nexp_data=%0d",trans_sb_h.rd_data,exp_data),UVM_LOW);
           end
	  act_queue.delete(); 
      endtask : compare

      function void write(fifo_trans trans_h);
	// copy trans_h(monitor) to trans_sb(scoreboard)..
	trans_sb_h.copy(trans_h);

	act_queue.push_back(trans_h.wr_data);
   //     $display("Act_que = %p",act_queue);
      endfunction :write

endclass

`endif
