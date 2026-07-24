
typedef enum{WRITE_ONLY, READ_ONLY, WRITE_THEN_READ, WRITE_PARALLEL_READ} wr_tx;
class axi_tx extends uvm_sequence_item;//it will allocate some specific id to specific pkt 
 //factory registration 
 `uvm_object_utils(axi_tx)
 function new(string name="");
	 super.new(name);
 endfunction 

 //including 5 channels axi signals 
 
 //1.write address channel
   rand wr_tx  rd;
   rand logic [31:0] awaddr;
   rand logic [7:0] awid;
   rand logic awvalid;
   logic awready;
   rand logic [3:0] awcache;
   rand logic [1:0] awlock;
   rand logic [2:0] awprot;
   rand logic [1:0] awburst;
   rand logic [3:0] awlen;
   rand logic [2:0] awsize;
 //2.write data channel
   rand logic [1023:0] wdata[$];//maximum supports 1024bits 
   rand logic [127:0] wstrb;//maximum 128 bits 
   rand logic wlast;
   rand logic wvalid;
   rand logic [7:0] wid;
      logic wready;
 //3.write response channel
   rand logic bready;
         logic [1:0] bresp;//from slave 
	 logic bvalid;
	 logic [7:0] bid;
 //4.read address channel
   rand logic [31:0] araddr;
   rand logic [7:0] arid;
   rand logic arvalid;
   logic arready;
   rand logic [3:0] arcache;
   rand  logic [1:0] arlock;
   rand logic [2:0] arprot;
   rand logic [1:0] arburst;
   rand logic [3:0] arlen;
   rand logic [2:0] arsize;
       
 //5.read data channel
    rand logic rready;
    logic [1023:0] rdata[$];
    logic rvalid;
    logic [1:0] rresp;
    logic [7:0] rid;
    logic rlast;	  

  
//randmized awlen=3  wdata.size=4  wdata[0]=32'h11223344 wdata[1]=32'haabbccdd  wdata[2]=32'h55667788 wdata[3]=1a1b1c1d 
//
//for(int i=0; i<=tx.awlen; i++)begin 
//first posedge clk 
//       svif.wdata=tx.wdata[i];
//       @(posedge viif.aclk);
//       end
//       second clock cycle 

//
//
//awlen=4   wdata.size=5   wdata[0] wdata[1]  wdata[2]  wdata[3]  wdata[4]
//awlen15   wdata.size=16   wdata[0] to wdata[16] will updated some random
//value 
  constraint c1{
	        wdata.size() ==16;//awlen also maximum 16 beats only possible 
	     }

	     constraint c2{
		     soft  wid==awid;
	          }

		  constraint c3{
			    soft  awburst<3;
	     }

	     constraint addr{
		      soft awaddr<10000;
	               soft araddr<10000;
	       }
	       //

       endclass

       //improving functional coverage 
       //assertion x progation check
       //100mhz   assetion
       //
       //AXI4 --
  //---------------------------------------------- 


