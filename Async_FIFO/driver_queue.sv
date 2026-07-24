
`ifndef FIFO_DRV_SV
`define FIFO_DRV_SV

class fifo_drv extends uvm_driver #(fifo_trans);
     
    `uvm_component_utils(fifo_drv)					// factory registration
   
    virtual fifo_inf.DRV_W_CB vif_w;
    virtual fifo_inf.DRV_R_CB vif_r;    

 //   semaphore key ;	

    bit [`DATA_SIZE-1:0] write_que[$];
    bit [`DATA_SIZE-1:0] read_que[$];	

    function new(string name="fifo_drv", uvm_component parent);
	super.new(name,parent);
//	key = new(1);
    endfunction

    task run_phase (uvm_phase phase);
      forever begin
       seq_item_port.get_next_item(req); 	     
        drive(req); 	       
        drive_stimulus(req);
       seq_item_port.item_done();
      end
    endtask :run_phase

    task drive(fifo_trans req);
        fork 
	  begin
	   if (req.wr_enb==1'b1) 	  
            write_que.push_back(req.wr_data);
	    @(vif_w.drv_w_cb);	          // wait for write clock
           end
          begin 
	   if (req.rd_enb==1'b1) 
            read_que.push_back(req.rd_enb);
            @(vif_r.drv_r_cb);		  //  wait for read clock		
           end	   
        join_any
	disable fork;
//	$display("---------------drive---------");
    endtask : drive

    task drive_stimulus(fifo_trans req);
      fork
        begin	      
        if (req.wr_enb==1'b1) 	  
         write(req);     
         end
        begin	 
        if (req.rd_enb==1'b1) 	  
         read(req);
         end   
      join_any
//	$display("---------------drive-stimulus--------");
    endtask :drive_stimulus

   
    task write (fifo_trans req);
       vif_w.drv_w_cb.wr_enb <= req.wr_enb;     
       vif_w.drv_w_cb.wr_data<= write_que.pop_front;
      $display($time,"DRIVER........WR_ENB =%0d \t\tWR_DATA =%0d",vif_w.drv_w_cb.wr_enb,vif_w.drv_w_cb.wr_data); 
    endtask : write

    task read (fifo_trans req);
       vif_r.drv_r_cb.rd_enb <= read_que.pop_front;      
    endtask : read
 

endclass

`endif



