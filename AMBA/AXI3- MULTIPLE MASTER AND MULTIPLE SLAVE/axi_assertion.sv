module usb_assertion(aclk,aresetn,awaddr,awid,awvalid,awready,awsize,awlen,awburst, awprot,awlock,awcache,wdata,wstrb,wlast,wid,wvalid,wready,bid,bvalid,bready,bresp,araddr,arid,arvalid,arready,arlen,arsize,arburst,arlock,arprot,arcache,rdata,rid,rlast,rresp,rvalid,rready);


input aclk; 
input aresetn;
input[31:0] awaddr; 
input[7:0] awid; 
input awvalid;
input awready; 
input [2:0] awsize; 
input [3:0]awlen; 
input [1:0]awburst; 
input[2:0]  awprot; 
input[1:0] awlock;
input[3:0] awcache; 
input[31:0] wdata;
input [3:0]wstrb; 
input wlast;
input[7:0] wid; 
input wvalid; 
input wready; 
input[7:0] bid; 
input bvalid; 
input bready; 
input [1:0] bresp; 
input [31:0]araddr;
input [7:0]arid; 
input arvalid;
input arready;
input[3:0] arlen;
input[2:0] arsize;
input[1:0] arburst;
input[1:0] arlock; 
input[2:0] arprot; 
input[3:0] arcache;
input[31:0] rdata;
input[7:0] rid;
input rlast;
input[1:0] rresp; 
input rvalid;
input rready;

//when write address channel completed, next clock cycle only write data
//strated or not, if next clock cycle write data strated assertion pass,
	//otherwise assertion fail 
sequence seq;

(awvalid ==1 && awready==1);

endsequence 

//posedge or negedge 
property p;
	@(posedge aclk) seq |=> ##1 (wvalid==1) ;
endproperty

AWVALIDTOWVALID:assert property(p) $display("ASSERTION PASS wvalid=%d time=%d", wvalid,$time);
               else
		       $error("ASSERTION FAIL AWVALID wvalid=%d time=%d",wvalid,$time);


//Write data write response 
property p2;
	@(posedge aclk)  (wlast==1) |=> (bready==1);
endproperty 


WLASTTOBREADY:assert property(p2) $display("ASSERTION PASS  WLAST time=%d", $time);
               else
		       $error("ASSERTION FAIL WLAST time=%d",$time);



//READ ADDRESS 	       
sequence seq2;

(arvalid ==1 && arready==1);

endsequence 

//posedge or negedge 
property p3;
	@(posedge aclk) seq2 |=> ##1 (rready==1) ;
endproperty

ARVALIDTORVALID:assert property(p3) $display("ASSERTION PASS ARVALID time=%d", $time);
               else
		       $error("ASSERTION FAIL ARVALID time=%d",$time);


//cover property mainly observed in the form of functional coverage 
//1bin is created 
AWVALID:cover property(p);
WLAST:cover property(p2);  
ARVALID:cover property(p3);





//X-propogation 
//Glitch checks
//Clock frequency checks

endmodule 


//pcie assetion 
module pcie_assertion(aclk,aresetn,awaddr,awid,awvalid,awready,awsize,awlen,awburst, awprot,awlock,awcache,wdata,wstrb,wlast,wid,wvalid,wready,bid,bvalid,bready,bresp,araddr,arid,arvalid,arready,arlen,arsize,arburst,arlock,arprot,arcache,rdata,rid,rlast,rresp,rvalid,rready);


input aclk; 
input aresetn;
input[31:0] awaddr; 
input[7:0] awid; 
input awvalid;
input awready; 
input [2:0] awsize; 
input [3:0]awlen; 
input [1:0]awburst; 
input[2:0]  awprot; 
input[1:0] awlock;
input[3:0] awcache; 
input[31:0] wdata;
input [3:0]wstrb; 
input wlast;
input[7:0] wid; 
input wvalid; 
input wready; 
input[7:0] bid; 
input bvalid; 
input bready; 
input [1:0] bresp; 
input [31:0]araddr;
input [7:0]arid; 
input arvalid;
input arready;
input[3:0] arlen;
input[2:0] arsize;
input[1:0] arburst;
input[1:0] arlock; 
input[2:0] arprot; 
input[3:0] arcache;
input[31:0] rdata;
input[7:0] rid;
input rlast;
input[1:0] rresp; 
input rvalid;
input rready;

//when write address channel completed, next clock cycle only write data
//strated or not, if next clock cycle write data strated assertion pass,
	//otherwise assertion fail 
sequence seq;

(awvalid ==1 && awready==1);

endsequence 

//posedge or negedge 
property p;
	@(posedge aclk) seq |=> ##1 (wvalid==1) ;
endproperty

AWVALIDTOWVALID:assert property(p) $display("ASSERTION PASS wvalid=%d time=%d", wvalid,$time);
               else
		       $error("ASSERTION FAIL AWVALID wvalid=%d time=%d",wvalid,$time);


//Write data write response 
property p2;
	@(posedge aclk)  (wlast==1) |=> (bready==1);
endproperty 


WLASTTOBREADY:assert property(p2) $display("ASSERTION PASS  WLAST time=%d", $time);
               else
		       $error("ASSERTION FAIL WLAST time=%d",$time);



//READ ADDRESS 	       
sequence seq2;

(arvalid ==1 && arready==1);

endsequence 

//posedge or negedge 
property p3;
	@(posedge aclk) seq2 |=> ##1 (rready==1) ;
endproperty

ARVALIDTORVALID:assert property(p3) $display("ASSERTION PASS ARVALID time=%d", $time);
               else
		       $error("ASSERTION FAIL ARVALID time=%d",$time);


//cover property mainly observed in the form of functional coverage 
//1bin is created 
AWVALID:cover property(p);
WLAST:cover property(p2);  
ARVALID:cover property(p3);





//X-propogation 
//Glitch checks
//Clock frequency checks

endmodule 



//proc assertion 
module proc_assertion(aclk,aresetn,awaddr,awid,awvalid,awready,awsize,awlen,awburst, awprot,awlock,awcache,wdata,wstrb,wlast,wid,wvalid,wready,bid,bvalid,bready,bresp,araddr,arid,arvalid,arready,arlen,arsize,arburst,arlock,arprot,arcache,rdata,rid,rlast,rresp,rvalid,rready);


input aclk; 
input aresetn;
input[31:0] awaddr; 
input[7:0] awid; 
input awvalid;
input awready; 
input [2:0] awsize; 
input [3:0]awlen; 
input [1:0]awburst; 
input[2:0]  awprot; 
input[1:0] awlock;
input[3:0] awcache; 
input[31:0] wdata;
input [3:0]wstrb; 
input wlast;
input[7:0] wid; 
input wvalid; 
input wready; 
input[7:0] bid; 
input bvalid; 
input bready; 
input [1:0] bresp; 
input [31:0]araddr;
input [7:0]arid; 
input arvalid;
input arready;
input[3:0] arlen;
input[2:0] arsize;
input[1:0] arburst;
input[1:0] arlock; 
input[2:0] arprot; 
input[3:0] arcache;
input[31:0] rdata;
input[7:0] rid;
input rlast;
input[1:0] rresp; 
input rvalid;
input rready;

//when write address channel completed, next clock cycle only write data
//strated or not, if next clock cycle write data strated assertion pass,
	//otherwise assertion fail 
sequence seq;

(awvalid ==1 && awready==1);

endsequence 

//posedge or negedge 
property p;
	@(posedge aclk) seq |=> ##1 (wvalid==1) ;
endproperty

AWVALIDTOWVALID:assert property(p) $display("ASSERTION PASS wvalid=%d time=%d", wvalid,$time);
               else
		       $error("ASSERTION FAIL AWVALID wvalid=%d time=%d",wvalid,$time);


//Write data write response 
property p2;
	@(posedge aclk)  (wlast==1) |=> (bready==1);
endproperty 


WLASTTOBREADY:assert property(p2) $display("ASSERTION PASS  WLAST time=%d", $time);
               else
		       $error("ASSERTION FAIL WLAST time=%d",$time);



//READ ADDRESS 	       
sequence seq2;

(arvalid ==1 && arready==1);

endsequence 

//posedge or negedge 
property p3;
	@(posedge aclk) seq2 |=> ##1 (rready==1) ;
endproperty

ARVALIDTORVALID:assert property(p3) $display("ASSERTION PASS ARVALID time=%d", $time);
               else
		       $error("ASSERTION FAIL ARVALID time=%d",$time);


//cover property mainly observed in the form of functional coverage 
//1bin is created 
AWVALID:cover property(p);
WLAST:cover property(p2);  
ARVALID:cover property(p3);





//X-propogation 
//Glitch checks
//Clock frequency checks

endmodule 

