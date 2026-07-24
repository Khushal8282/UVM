`define PNTR__WIDTH      4   
`define DATA__WIDTH      8
`define MEM__DEPTH       16 

module async_fifo (write_clk, read_clk, reset_n, wr_enb, rd_enb, data_in, data_out, full, empty, almost_empty, almost_full);
	
	//port direction
	//input signals
	input write_clk, wr_enb;
	input read_clk, rd_enb;
	input reset_n;
	input [(`DATA__WIDTH-1):0] data_in;
	
	//output signals
	output reg [(`DATA__WIDTH-1):0] data_out;
	output full, almost_full;
	output empty, almost_empty;
	
	//internal signals
	reg [`PNTR__WIDTH:0] write_pointer;
	reg [`PNTR__WIDTH:0] read_pointer;
	
	//internal memory
	reg [(`DATA__WIDTH-1):0] mem [0:(`MEM__DEPTH-1)];
	reg [`PNTR__WIDTH:0] i;

  //memory initialisation
	always @(posedge write_clk, posedge read_clk, negedge reset_n) 
    begin	
      if (reset_n == 0) begin
        for(i=0; i<`MEM__DEPTH; i=i+1) begin
          mem[i] <= 8'b0;
        end
      end
    end
    
  //write logic
  always @(posedge write_clk, negedge reset_n) 
    begin
      if(reset_n == 0) begin
        write_pointer <= 0;
      end
      else begin
        if(wr_enb && !full)begin
          mem[write_pointer[(`PNTR__WIDTH-1):0]] <= data_in;
          write_pointer <= write_pointer + 1;
        end
      end
    end

  //read logic
  always@(posedge read_clk, negedge reset_n)
    begin
      if (reset_n == 0) begin
        read_pointer <= 4'd0;
      end
      else begin
        if(rd_enb && !empty)begin
          data_out <= mem[read_pointer[(`PNTR__WIDTH-1):0]];
          read_pointer <= read_pointer + 1;
        end
      end
    end

  //full, empty, almost_empty, almost_full logic
	assign full = ((write_pointer[`PNTR__WIDTH] !== read_pointer[`PNTR__WIDTH]) && write_pointer[(`PNTR__WIDTH-1):0] == read_pointer[(`PNTR__WIDTH-1):0]) ? 1 : 0;
	
  assign empty = (write_pointer == read_pointer) ? 1 : 0;

  assign almost_full = ((read_pointer - write_pointer == `MEM__DEPTH + 1)  ||  (write_pointer - read_pointer == `MEM__DEPTH-1)) ? 1 : 0;

	assign almost_empty = (write_pointer - read_pointer == (1 ||(`MEM__DEPTH*2-1))) ? 1 : 0;


endmodule


