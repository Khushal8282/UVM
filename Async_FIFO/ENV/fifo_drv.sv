

`ifndef FIFO_DRV_SV
`define FIFO_DRV_SV

class fifo_drv extends uvm_driver #(fifo_trans);
    
    // factory registration
    `uvm_component_utils(fifo_drv)   
    
    //virtual interface
    virtual fifo_inf vif;
      //   semaphore key ;	

    fifo_trans write_que[$];
    fifo_trans read_que[$];	
    
    // function new consturctor
    function new(string name="fifo_drv", uvm_component parent);
	super.new(name,parent);
    //	key = new(1);
    endfunction

 
    task run_phase (uvm_phase phase);
      fork  	    
        forever begin
          drive();                     
	  end	
	drive_stimulas();
      join
    endtask :run_phase

    task drive();
      fifo_trans req;	    
      seq_item_port.get_next_item(req);	 	
      fork 
       push(req);	
       pop(req);	
      join
      seq_item_port.item_done();      
    endtask : drive	

     // wait for write clk and push the wr_data in write queue
     task push (fifo_trans req);
       if (req.wr_enb==1'b1) begin	  
         write_que.push_back(req);
         @(posedge vif.wclk);	          // wait for write clock
         end
      endtask :push
          
      // wait for read clk and push the rd_enb in read queue
      task pop (fifo_trans req );
         if (req.rd_enb==1'b1)begin 
           read_que.push_back(req);
           @(posedge vif.rclk);		  //  wait for read clock		
           end
       endtask : pop
          
      // after driving into queue is complete we drive to dut via interface
      task drive_stimulas();  
       forever begin	     
       fork
	 write();			 			// this method is for drive data for write signal  	
	 read();			 			// this method is for drive data for read signal
       join_any 
       end       
      endtask	     

      task write ();
        fifo_trans req;
        forever begin 
         wait(write_que.size() != 1'b0); 			// wait for queue
         disable fork;
           @(posedge vif.wclk);
	   req = write_que.pop_front();  			
           vif.wr_enb  = req.wr_enb;
	   if (vif.wr_enb ==1 && vif.fifo_full==0) begin 	   
            vif.wr_data <= req.wr_data;
    	    end //if
	if (req.wr_enb)					// this logic is for deassert the wr_enb signal
	  fork
	   begin
	    @(posedge vif.wclk);		    
	     vif.wr_enb <= 1'b0;
	     end // fork
	   join_none
	    write_que.delete();
            $display($time,"DRIVER........\tWR_ENB =%0d\tWR_DATA =%0d",vif.wr_enb,vif.wr_data);     
	  end // forever 	
        endtask : write

        task read ();
          fifo_trans req;
          forever begin
	    wait(read_que.size() != 1'b0);
	    disable fork;
	      @(posedge vif.rclk);
	        req = read_que.pop_front();	
                vif.rd_enb = req.rd_enb; 
                if (req.rd_enb)
	         fork
	           begin
	            @(posedge vif.rclk);		      
                    vif.rd_enb <= 1'b0;
	           end // if
	         join_none
	     read_que.delete();	
             $display($time,"DRIVER........RD_ENB =%0d",vif.rd_enb);     
            end  //forever
	 endtask : read
 
endclass

`endif
        
    /*
    task run_phase (uvm_phase phase);
      forever begin
        seq_item_port.get_next_item(req);
        send_to_dut(req);
        seq_item_port.item_done();
      end
    endtask :run_phase

    task send_to_dut(fifo_trans req);
      fork	    
        push(req);      
        pop(req);      
      join_any
      disable fork;
    endtask :send_to_dut

   
    task push (fifo_trans req);
       @(vif_w.drv_w_cb);
 //      key.get(1);
        vif_w.drv_w_cb.wr_enb  <= req.wr_enb;
        vif_w.drv_w_cb.wr_data <= req.wr_data;
       $display($time,"WR_ENB =%0d\t\tWR_DATA =%0d",req.wr_enb,req.wr_data);	
 //      key.put(1);          
    endtask : push

    task pop (fifo_trans req);
      @(vif_r.drv_r_cb);
 //      key.get(1);      
        vif_r.drv_r_cb.rd_enb  <= req.rd_enb;
 //      key.put(1);
    endtask :pop
*/ 



