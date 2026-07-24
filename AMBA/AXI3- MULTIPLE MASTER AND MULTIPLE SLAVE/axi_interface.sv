

//USB INTERFACE size 128 bits 
interface usb_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [127:0] wdata;//maximum supports 1024 logics 
      logic [15:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [127:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   
endinterface 


//PCIE INTERFACE size 128 bits 
interface pcie_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [511:0] wdata;//maximum supports 1024 logics 
      logic [63:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [511:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   




endinterface 


//PROCESSOR INTERFACE 256 bit  
interface proc_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [255:0] wdata;//maximum supports 1024 logics 
      logic [31:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [255:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   

endinterface 


//CACHE INTERFACE   128 bit 

interface cache_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [127:0] wdata;//maximum supports 1024 logics 
      logic [15:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [127:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   




endinterface 

//ddr interface 511bit 


interface ddr_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [511:0] wdata;//maximum supports 1024 logics 
      logic [63:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [511:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   




endinterface 


//DDR interface 512 bits 


interface sram_interface(input bit aclk, aresetn);
//group of all signals 

//1.write address channel
      logic [31:0] awaddr;
      logic [7:0] awid;
      logic awvalid;
      logic awready;
      logic [3:0] awcache;
      logic [1:0] awlock;
      logic [2:0] awprot;
      logic [1:0] awburst;
      logic [3:0] awlen;
      logic [2:0] awsize;
 //2.write data channel
      logic [255:0] wdata;//maximum supports 1024 logics 
      logic [31:0] wstrb;//maximum 128  logics 
      logic wlast;
      logic wvalid;
      logic [7:0] wid;
      logic wready;
 //3.write response channel
      logic bready;
      logic [1:0] bresp;//from slave 
      logic bvalid;
      logic [7:0] bid;
 //4.read address channel
      logic [31:0] araddr;
      logic [7:0] arid;
      logic arvalid;
      logic arready;
      logic [3:0] arcache;
      logic [1:0] arlock;
      logic [2:0] arprot;
      logic [1:0] arburst;
      logic [3:0] arlen;
      logic [2:0] arsize;
       
 //5.read data channel
     logic rready;
     logic [255:0] rdata;
     logic rvalid;
     logic [1:0] rresp;
     logic [7:0] rid;
     logic rlast;
//one clocking for master driver 
clocking  master_drv@(posedge aclk);     
//1.write address channel
   // default input #0 output #1;
      output  awaddr;
      output awid;
      output awvalid;
      input awready;
      output awcache;
      output awlock;
      output awprot;
      output awburst;
      output awlen;
      output awsize;
 //2.write data channel
      output wdata;//maximum supports 1024 logics 
      output wstrb;//maximum 128  logics 
      output wlast;
      output wvalid;
      output wid;
      input wready;
 //3.write response channel
      output bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      output  araddr;
      output arid;
      output arvalid;
      input arready;
      output arcache;
      output arlock;
      output arprot;
      output arburst;
      output arlen;
      output arsize;
             
 //5.read data channel
     output rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 
//clocking for slave driver 
clocking  slave_drv@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
      output awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      output wready;
 //3.write response channel
      input bready;
      output bresp;//from slave 
      output bvalid;
      output bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      output arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     output rdata;
     output rvalid;
     output rresp;
     output rid;
     output  rlast;
endclocking 

//clocking for monitor 
//modport for master driver 
modport master_mod(clocking master_drv);
//modport for slave driver 
//modport for monitor 
modport   slave_mod(clocking slave_drv);     




//clocking block of monitor
//clocking for slave driver 
clocking  mon_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of monitor
modport   mon_mod(clocking mon_cb); 

//asserrtion 

clocking  asn_cb@(posedge aclk);
     //  default 	 input #0  output #1;
      input aresetn;	
//1.write address channel
      input  awaddr;
      input awid;
      input awvalid;
       input awready;
      input awcache;
      input awlock;
      input awprot;
      input awburst;
      input awlen;
      input awsize;
 //2.write data channel
      input wdata;//maximum supports 1024 logics 
      input wstrb;//maximum 128  logics 
      input wlast;
      input wvalid;
      input wid;
      input wready;
 //3.write response channel
      input bready;
      input bresp;//from slave 
      input bvalid;
      input bid;
 //4.read address channel
      input  araddr;
      input arid;
      input arvalid;
      input arready;
      input arcache;
      input arlock;
      input arprot;
      input arburst;
      input arlen;
      input arsize;
             
 //5.read data channel
     input rready;
     input rdata;
     input rvalid;
     input rresp;
     input rid;
     input  rlast;
endclocking 

//motport of assertion
modport   asn_mod(clocking mon_cb);   




endinterface 


