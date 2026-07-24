`ifndef FIFO_INF_SV
`define FIFO_INF_SV

interface fifo_inf(input bit wclk ,rclk);
 
   // write signals
     logic 		    rst_n;
     logic [`DATA_SIZE-1:0] wr_data=0;
     logic 		    wr_enb=0;
     logic		    fifo_full;
     logic 		    almost_full;	 
   //read signals
     logic		    rd_enb=0;
     logic [`DATA_SIZE-1:0] rd_data;
     logic  		    fifo_empty;
     logic 		    almost_empty;					    
  endinterface : fifo_inf

`endif
