
`define DATA_SIZE 8
`define ADDR_SIZE 4
`define DEPTH 16


module asyn_fifo ( 
                   //write signals
				   input wclk,								// wclk =10 ns
				   input w_rst,
				   input [`DATA_SIZE-1:0] wr_data,
				   input wr_enb,
				   // read signals
				   input rclk,								// rclk =20 ns
				   input r_rst,
				   input rd_enb,
				   output reg[`DATA_SIZE-1:0] rd_data,
				   output reg fifo_full,
				   output reg fifo_empty
				  );  
	reg [`ADDR_SIZE:0]   wr_ptr, wr_ptr_sync, wr_ptr_sync_nxt;				// write pointers registers	
	reg [`ADDR_SIZE:0]   rd_ptr, rd_ptr_sync, rd_ptr_sync_nxt;				// read pointers registers	
	reg [`DATA_SIZE-1:0] mem [0:`DEPTH-1];				
					
// wire for pointers that are converted in grey pointers....
	wire[`ADDR_SIZE:0] 	wr_ptr_grey; 			
	wire[`ADDR_SIZE:0] 	rd_ptr_grey;

// binary to grey converter....
	assign wr_ptr_grey = wr_ptr^(wr_ptr>>1);
	assign rd_ptr_grey = rd_ptr^(rd_ptr>>1);
     	
// full condition 	
	assign fifo_full =(rd_ptr_sync[`ADDR_SIZE:0] =={~wr_ptr_grey[`ADDR_SIZE:(`ADDR_SIZE-1)],wr_ptr_grey[(`ADDR_SIZE-2):0]}) ? 1'd1 : 1'd0;	
// empty condition
	assign fifo_empty=(rd_ptr_grey == wr_ptr_sync)? 1'd1:1'd0;
	
	int i ;
// always block for data is sending on wclk and synchronizer is running on wclk	
    always@(posedge wclk or negedge w_rst)	
      begin
	  if (!w_rst) begin
	    wr_ptr    <= 1'b0;
		
	   for(i=0; i<`DEPTH; i=i+1)begin
	       mem[i]<=1'b0; 		  
	   end 
	   end 	
	  else begin
// 2-flip flop double write_synchronizer		
	   rd_ptr_sync_nxt <= rd_ptr_grey;
	   rd_ptr_sync     <= rd_ptr_sync_nxt;
		

// never write in full fifo 
	  if (!fifo_full && wr_enb) begin
	    mem[wr_ptr_grey[`ADDR_SIZE-1:0]] <= wr_data;
	    wr_ptr <= wr_ptr + 1'b1;
	   end
       end
      end 
// always block for data receving on rclk and synchronizer is running om rclk 

    always@(posedge wclk or negedge r_rst)
      begin
	  if (!r_rst) begin
	    rd_ptr  <= 1'b0;
	    rd_data <= `DATA_SIZE'd0;
		rd_ptr_sync_nxt <= 'h0;
		rd_ptr_sync     <= 'h0;
		
           end 		
	  else begin
//	2-flip flop double read_synchronizer
        wr_ptr_sync_nxt <= wr_ptr_grey;
	    wr_ptr_sync     <= wr_ptr_sync_nxt;
		
		// never read from empty fifo
		if (!fifo_empty && rd_enb) begin
		 rd_data  <= mem[rd_ptr_grey[`ADDR_SIZE-1:0]];
		 rd_ptr <= rd_ptr + 1'b1;
	        end
	      end
	  end		

endmodule







