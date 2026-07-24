//`include"axi_inteface.sv"
//`timscale ---
module axi_top;

//clk & rst 
 bit aclk, aresetn;

//clock genration time, we will go with 50% duty cycle (posedge to negedge or
//negedge to posedge we need to mataine same time)

initial begin 
	forever #5 aclk=~aclk; //0ns aclk=0   5ns aclk=1   10ns aclk=0   15n aclk=1
end 

initial begin 
	aresetn=0;// slave driver in reset state 
	 repeat(1)@(posedge aclk);
	aresetn=1;//slave driver in active state 
end 

//we will include physical inteface 
usb_interface usbintf(aclk,aresetn);
pcie_interface pcieintf(aclk,aresetn);
proc_interface procintf(aclk,aresetn);
cache_interface cacheintf(aclk,aresetn);
ddr_interface ddrintf(aclk,aresetn);
sram_interface sramintf(aclk,aresetn);

axi_interconnect inter;

initial begin
       //pointin from physical to virtual 	
	     inter=new(usbintf,pcieintf,procintf,cacheintf,ddrintf,sramintf);
	     //calling run method 
	     inter.run();
     end



//we pointing physical interface to virtual interface config_db method 
initial begin 
	uvm_config_db#(virtual usb_interface)::set(null,"*","usbvif",usbintf);//virtual axi_interface vif
	uvm_config_db#(virtual pcie_interface)::set(null,"*","pcievif",pcieintf);//virtual axi_interface vif
	uvm_config_db#(virtual proc_interface)::set(null,"*","procvif",procintf);//virtual axi_interface vif
	uvm_config_db#(virtual cache_interface)::set(null,"*","cachevif",cacheintf);//virtual axi_interface vif
	uvm_config_db#(virtual ddr_interface)::set(null,"*","ddrvif",ddrintf);//virtual axi_interface vif
	uvm_config_db#(virtual sram_interface)::set(null,"*","sramvif",sramintf);//virtual axi_interface vif
	
end



//We will establich connection from assetion to interface 
usb_assertion  asert_usb(.aclk(aclk),.aresetn(aresetn),
	.awaddr(usbintf.asn_cb.awaddr),
	.awid(usbintf.asn_cb.awid),
	.awvalid(usbintf.asn_cb.awvalid),
	.awready(usbintf.asn_cb.awready),
	.awsize(usbintf.asn_cb.awsize),
	.awlen(usbintf.asn_cb.awlen),
	.awburst(usbintf.asn_cb.awburst), 
	.awprot(usbintf.asn_cb.awprot),
	.awlock(usbintf.asn_cb.awlock),
	.awcache(usbintf.asn_cb.awcache),
	.wdata(usbintf.asn_cb.wdata),
	.wstrb(usbintf.asn_cb.wstrb),
	.wlast(usbintf.asn_cb.wlast),
	.wid(usbintf.asn_cb.wid),
	.wvalid(usbintf.asn_cb.wvalid),
	.wready(usbintf.asn_cb.wready),
	.bid(usbintf.asn_cb.bid),
	.bvalid(usbintf.asn_cb.bvalid),
	.bready(usbintf.asn_cb.bready),
	.bresp(usbintf.asn_cb.bresp),
	.araddr(usbintf.asn_cb.araddr),
	.arid(usbintf.asn_cb.arid),
	.arvalid(usbintf.asn_cb.arvalid),
	.arready(usbintf.asn_cb.arready),
	.arlen(usbintf.asn_cb.arlen),
	.arsize(usbintf.asn_cb.arsize),
	.arburst(usbintf.asn_cb.arburst),
	.arlock(usbintf.asn_cb.arlock),
	.arprot(usbintf.asn_cb.arprot),
	.arcache(usbintf.asn_cb.arcache),
	.rdata(usbintf.asn_cb.rdata),
	.rid(usbintf.asn_cb.rid),
	.rlast(usbintf.asn_cb.rlast),
	.rresp(usbintf.asn_cb.rresp),
	.rvalid(usbintf.asn_cb.rvalid),
	.rready(usbintf.asn_cb.rready)        );
 

//PCIE ASSERTION CNENCTED PCIE INTERFACE 
 pcie_assertion  asert_pcie(.aclk(aclk),.aresetn(aresetn),
	.awaddr(pcieintf.asn_cb.awaddr),
	.awid(pcieintf.asn_cb.awid),
	.awvalid(pcieintf.asn_cb.awvalid),
	.awready(pcieintf.asn_cb.awready),
	.awsize(pcieintf.asn_cb.awsize),
	.awlen(pcieintf.asn_cb.awlen),
	.awburst(pcieintf.asn_cb.awburst), 
	.awprot(pcieintf.asn_cb.awprot),
	.awlock(pcieintf.asn_cb.awlock),
	.awcache(pcieintf.asn_cb.awcache),
	.wdata(pcieintf.asn_cb.wdata),
	.wstrb(pcieintf.asn_cb.wstrb),
	.wlast(pcieintf.asn_cb.wlast),
	.wid(pcieintf.asn_cb.wid),
	.wvalid(pcieintf.asn_cb.wvalid),
	.wready(pcieintf.asn_cb.wready),
	.bid(pcieintf.asn_cb.bid),
	.bvalid(pcieintf.asn_cb.bvalid),
	.bready(pcieintf.asn_cb.bready),
	.bresp(pcieintf.asn_cb.bresp),
	.araddr(pcieintf.asn_cb.araddr),
	.arid(pcieintf.asn_cb.arid),
	.arvalid(pcieintf.asn_cb.arvalid),
	.arready(pcieintf.asn_cb.arready),
	.arlen(pcieintf.asn_cb.arlen),
	.arsize(pcieintf.asn_cb.arsize),
	.arburst(pcieintf.asn_cb.arburst),
	.arlock(pcieintf.asn_cb.arlock),
	.arprot(pcieintf.asn_cb.arprot),
	.arcache(pcieintf.asn_cb.arcache),
	.rdata(pcieintf.asn_cb.rdata),
	.rid(pcieintf.asn_cb.rid),
	.rlast(pcieintf.asn_cb.rlast),
	.rresp(pcieintf.asn_cb.rresp),
	.rvalid(pcieintf.asn_cb.rvalid),
	.rready(pcieintf.asn_cb.rready)        );


//PROC ASSERTION CONENCTED TO PROC INTERFACE 
proc_assertion  asert_proc(.aclk(aclk),.aresetn(aresetn),
	.awaddr(procintf.asn_cb.awaddr),
	.awid(procintf.asn_cb.awid),
	.awvalid(procintf.asn_cb.awvalid),
	.awready(procintf.asn_cb.awready),
	.awsize(procintf.asn_cb.awsize),
	.awlen(procintf.asn_cb.awlen),
	.awburst(procintf.asn_cb.awburst), 
	.awprot(procintf.asn_cb.awprot),
	.awlock(procintf.asn_cb.awlock),
	.awcache(procintf.asn_cb.awcache),
	.wdata(procintf.asn_cb.wdata),
	.wstrb(procintf.asn_cb.wstrb),
	.wlast(procintf.asn_cb.wlast),
	.wid(procintf.asn_cb.wid),
	.wvalid(procintf.asn_cb.wvalid),
	.wready(procintf.asn_cb.wready),
	.bid(procintf.asn_cb.bid),
	.bvalid(procintf.asn_cb.bvalid),
	.bready(procintf.asn_cb.bready),
	.bresp(procintf.asn_cb.bresp),
	.araddr(procintf.asn_cb.araddr),
	.arid(procintf.asn_cb.arid),
	.arvalid(procintf.asn_cb.arvalid),
	.arready(procintf.asn_cb.arready),
	.arlen(procintf.asn_cb.arlen),
	.arsize(procintf.asn_cb.arsize),
	.arburst(procintf.asn_cb.arburst),
	.arlock(procintf.asn_cb.arlock),
	.arprot(procintf.asn_cb.arprot),
	.arcache(procintf.asn_cb.arcache),
	.rdata(procintf.asn_cb.rdata),
	.rid(procintf.asn_cb.rid),
	.rlast(procintf.asn_cb.rlast),
	.rresp(procintf.asn_cb.rresp),
	.rvalid(procintf.asn_cb.rvalid),
	.rready(procintf.asn_cb.rready)        );
 
 





//We will add plusargs to control out_of_order & overlaping transaction 
bit out_of_order_en;//if 1 out_of_order supported   if 0 out_of_order disable also supports 
bit overlaping_en;// if 1 overlaping is enabable if 0 overlaping is diable 
//default value of bit is 0 indicates default out_of_order disable and
//overlping disable
initial begin 
	$value$plusargs("OUT_OF_ORDER_EN=%d",out_of_order_en);//+OUT_OF_ORDER_EN=1
	$value$plusargs("OVERLAPING_EN=%d",overlaping_en);
	$display("out_of_order_en=%d",out_of_order_en);

	uvm_config_db#(bit)::set(null,"*","a",out_of_order_en);
	uvm_config_db#(bit)::set(null,"*","b",overlaping_en);
end


string testname;
//we need to include axi_test class
initial begin 
	$value$plusargs("TESTNAME=%s",testname);
	run_test(testname);
end

initial begin 
//	#200;
//	$finish;
end

endmodule



