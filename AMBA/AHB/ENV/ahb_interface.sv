`include "ahb_param.sv"
interface ahb_if(input bit Hclk);
	

//MASTER__SIGNAL

		//address and control signal

		logic [`AHB_MSTR_ADDR-1:0] Haddr;
		logic Hwrite;
		logic [`AHB_MSTR_DATA-1:0]Hwdata;
		logic [`AHB_MSTR_DATA-1:0] Hrdata;
		logic Hready = 1;
        //logic [31:0] start_addr;
		//logic H_RW;
		//logic [2:0]Hsize;
		logic [1:0]Hburst;
		logic [`BURST_LEN-1:0]burst_len;
		logic [1:0]Htrans;
		logic [3:0]Hsize;
		logic NO_OF_BYTES;
		
		//transfer and control
		logic Hresp;
	    logic Hready_out;
	    
	  
	
	

	//driver clocking block  //master
	clocking mdr_cb@(posedge Hclk);
		default input #1 output #1;
		input Hready;
		output Haddr,Hwrite,Hwdata,Hburst,burst_len,Htrans,Hresp,Hsize; //Hready;
	endclocking
	
	//monitor clocking block   //master
	clocking mmon_cb@(posedge Hclk);
		default input #1 output #1;
		input Hresp,Hwrite,Hready,Hburst,Htrans,Hwdata,Hrdata,Haddr;
	endclocking
	
	
    clocking sdr_cb @(posedge Hclk);
	    default input #1 output #1;
        output Hrdata,Hresp;
	    output Hready_out;
	    input Hwrite,Htrans,Hburst,Hsize,Haddr,Hwdata;
    endclocking
	

	clocking smon_cb @(posedge Hclk);
		default input #1 output #1;
		input Hwrite,Hwdata,Hrdata,Hready_out,Hready,Hsize,Hburst,Htrans, Haddr,burst_len;	
	endclocking
	


	modport MDR_MP (clocking mdr_cb);
	
	modport MMON_MP (clocking mmon_cb);

	modport SDR_MP (clocking sdr_cb);	

	modport SMON_MP (clocking smon_cb);
	
endinterface




	
		
	
	
