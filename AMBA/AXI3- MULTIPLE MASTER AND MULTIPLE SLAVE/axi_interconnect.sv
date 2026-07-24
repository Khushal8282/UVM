class axi_interconnect;

	//we need to include all interfaces
	virtual usb_interface usbintf;
	virtual pcie_interface pcieintf;
	virtual proc_interface procintf;
	virtual cache_interface cacheintf;
	virtual ddr_interface ddrintf;
	virtual sram_interface sramintf;

	bit usb_cache_lock=0;
	bit pcie_cache_lock=0;



	//directly we cant able to acess interface signals by using virtual
	//interface handel before need o point physical interface to virtual
	//interface 
	function new(virtual usb_interface usbintf, virtual pcie_interface pcieintf, virtual proc_interface procintf, virtual cache_interface cacheintf, virtual ddr_interface ddrintf, virtual sram_interface sramintf);
		this.usbintf=usbintf;
		this.pcieintf=pcieintf;
		this.procintf=procintf;
		this.cacheintf=cacheintf;
		this.ddrintf=ddrintf;
		this.sramintf=sramintf;
	endfunction 	


	task run();
		forever begin 
			#1;

		  if(usbintf.awlock==0 || pcieintf.awlock==0 || procintf.awlock==0)begin 

			  

              	//USB genrate request to connect CACHE memeory 
			if(usbintf.awaddr>=0 && usbintf.awaddr<=10000 )begin 

			    //write address channel
			    cacheintf.awaddr = usbintf.awaddr;
			    cacheintf.awid = usbintf.awid;
			    cacheintf.awvalid = usbintf.awvalid;
			    cacheintf.awlen = usbintf.awlen;
			    cacheintf.awsize = usbintf.awsize;
			    cacheintf.awburst = usbintf.awburst;
			    cacheintf.awlock = usbintf.awlock;
			    cacheintf.awprot = usbintf.awprot;
			    cacheintf.awcache = usbintf.awcache;
			    usbintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=usbintf.wdata;
			     cacheintf.wstrb=usbintf.wstrb;
			     cacheintf.wid=usbintf.wid;
			     cacheintf.wlast=usbintf.wlast;
			     cacheintf.wvalid=usbintf.wvalid;
			     usbintf.wready=cacheintf.wready;
			    //write reponse channel
			       usbintf.bresp=cacheintf.bresp;
			       usbintf.bid=cacheintf.bid;
			       usbintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=usbintf.bready;
			    //read address channel
			    cacheintf.araddr = usbintf.araddr;
			    cacheintf.arid = usbintf.arid;
			    cacheintf.arvalid = usbintf.arvalid;
			    cacheintf.arlen = usbintf.arlen;
			    cacheintf.arsize = usbintf.arsize;
			    cacheintf.arburst = usbintf.arburst;
			    cacheintf.arlock = usbintf.arlock;
			    cacheintf.arprot = usbintf.arprot;
			    cacheintf.arcache = usbintf.arcache;
			    usbintf.arready = cacheintf.arready;

			    //read data channel 
			    usbintf.rdata=cacheintf.rdata;
			    usbintf.rid=cacheintf.rid;
			    usbintf.rresp=cacheintf.rresp;
			    usbintf.rvalid=cacheintf.rvalid;
			    usbintf.rlast=cacheintf.rlast;
			    cacheintf.rready=usbintf.rready;
			    if(usbintf.awburst==3 || usbintf.arburst==3 || usbintf.awlock==3 || usbintf.arlock==3)begin 
				      usbintf.awready=1;
				      usbintf.wready=1;
				      if(usbintf.wlast==1)begin
					           usbintf.bvalid<=1;
					           usbintf.bresp<=3;
						   
					   end
					   usbintf.arready=1;
					   usbintf.rvalid=1;
				   end

		    end
	       

			//USB genrate request to connect DDR memeory 
			if(usbintf.awaddr>=1001 && usbintf.awaddr<=2000)begin 
			    ddrintf.awaddr = usbintf.awaddr;
			    ddrintf.awid = usbintf.awid;
			    ddrintf.awvalid = usbintf.awvalid;
			    ddrintf.awlen = usbintf.awlen;
			    ddrintf.awsize = usbintf.awsize;
			    ddrintf.awburst = usbintf.awburst;
			    ddrintf.awlock = usbintf.awlock;
			    ddrintf.awprot = usbintf.awprot;
			    ddrintf.awcache = usbintf.awcache;
			    usbintf.awready = ddrintf.awready;

			    //write data channel
			     ddrintf.wdata=usbintf.wdata;
			     ddrintf.wstrb=usbintf.wstrb;
			     ddrintf.wid=usbintf.wid;
			     ddrintf.wlast=usbintf.wlast;
			     ddrintf.wvalid=usbintf.wvalid;
			     usbintf.wready=ddrintf.wready;
			    //write reponse channel
			       usbintf.bresp=ddrintf.bresp;
			       usbintf.bid=ddrintf.bid;
			       usbintf.bvalid=ddrintf.bvalid;
			       ddrintf.bready=usbintf.bready;
			    //read address channel
			    ddrintf.araddr = usbintf.araddr;
			    ddrintf.arid = usbintf.arid;
			    ddrintf.arvalid = usbintf.arvalid;
			    ddrintf.arlen = usbintf.arlen;
			    ddrintf.arsize = usbintf.arsize;
			    ddrintf.arburst = usbintf.arburst;
			    ddrintf.arlock = usbintf.arlock;
			    ddrintf.arprot = usbintf.arprot;
			    ddrintf.arcache = usbintf.arcache;
			    usbintf.arready = ddrintf.arready;

			    //read data channel 
			    usbintf.rdata=ddrintf.rdata;
			    usbintf.rid=ddrintf.rid;
			    usbintf.rresp=ddrintf.rresp;
			    usbintf.rvalid=ddrintf.rvalid;
			    usbintf.rlast=ddrintf.rlast;
			    ddrintf.rready=usbintf.rready;		
	    	    end


			if(usbintf.awaddr>=2001 && usbintf.awaddr<=3000)begin
			       sramintf.awaddr = usbintf.awaddr;
			    sramintf.awid = usbintf.awid;
			    sramintf.awvalid = usbintf.awvalid;
			    sramintf.awlen = usbintf.awlen;
			    sramintf.awsize = usbintf.awsize;
			    sramintf.awburst = usbintf.awburst;
			    sramintf.awlock = usbintf.awlock;
			    sramintf.awprot = usbintf.awprot;
			    sramintf.awcache = usbintf.awcache;
			    usbintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=usbintf.wdata;
			     sramintf.wstrb=usbintf.wstrb;
			     sramintf.wid=usbintf.wid;
			     sramintf.wlast=usbintf.wlast;
			     sramintf.wvalid=usbintf.wvalid;
			     usbintf.wready=sramintf.wready;
			    //write reponse channel
			       usbintf.bresp=sramintf.bresp;
			       usbintf.bid=sramintf.bid;
			       usbintf.bvalid=sramintf.bvalid;
			       sramintf.bready=usbintf.bready;
			    //read address channel
			    sramintf.araddr = usbintf.araddr;
			    sramintf.arid = usbintf.arid;
			    sramintf.arvalid = usbintf.arvalid;
			    sramintf.arlen = usbintf.arlen;
			    sramintf.arsize = usbintf.arsize;
			    sramintf.arburst = usbintf.arburst;
			    sramintf.arlock = usbintf.arlock;
			    sramintf.arprot = usbintf.arprot;
			    sramintf.arcache = usbintf.arcache;
			    usbintf.arready = sramintf.arready;

			    //read data channel 
			    usbintf.rdata=sramintf.rdata;
			    usbintf.rid=sramintf.rid;
			    usbintf.rresp=sramintf.rresp;
			    usbintf.rvalid=sramintf.rvalid;
			    usbintf.rlast=sramintf.rlast;
			    sramintf.rready=usbintf.rready;	
			end

			//PCIE TO CACAHE
			if(pcieintf.awaddr>=0 && pcieintf.awaddr<=1000)begin

			    cacheintf.awaddr = pcieintf.awaddr;
			    cacheintf.awid = pcieintf.awid;
			    cacheintf.awvalid = pcieintf.awvalid;
			    cacheintf.awlen = pcieintf.awlen;
			    cacheintf.awsize = pcieintf.awsize;
			    cacheintf.awburst = pcieintf.awburst;
			    cacheintf.awlock = pcieintf.awlock;
			    cacheintf.awprot = pcieintf.awprot;
			    cacheintf.awcache = pcieintf.awcache;
			    pcieintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=pcieintf.wdata;
			     cacheintf.wstrb=pcieintf.wstrb;
			     cacheintf.wid=pcieintf.wid;
			     cacheintf.wlast=pcieintf.wlast;
			     cacheintf.wvalid=pcieintf.wvalid;
			     pcieintf.wready=cacheintf.wready;
			    //write reponse channel
			       pcieintf.bresp=cacheintf.bresp;
			       pcieintf.bid=cacheintf.bid;
			       pcieintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=pcieintf.bready;
			    //read address channel
			    cacheintf.araddr = pcieintf.araddr;
			    cacheintf.arid = pcieintf.arid;
			    cacheintf.arvalid = pcieintf.arvalid;
			    cacheintf.arlen = pcieintf.arlen;
			    cacheintf.arsize = pcieintf.arsize;
			    cacheintf.arburst = pcieintf.arburst;
			    cacheintf.arlock = pcieintf.arlock;
			    cacheintf.arprot = pcieintf.arprot;
			    cacheintf.arcache = pcieintf.arcache;
			    pcieintf.arready = cacheintf.arready;

			    //read data channel 
			    pcieintf.rdata=cacheintf.rdata;
			    pcieintf.rid=cacheintf.rid;
			    pcieintf.rresp=cacheintf.rresp;
			    pcieintf.rvalid=cacheintf.rvalid;
			    pcieintf.rlast=cacheintf.rlast;
			    cacheintf.rready=pcieintf.rready;
		        end
			//PCIE TO DDR
			if(pcieintf.awaddr>=1001 && pcieintf.awaddr<=2000)begin
			//	$display("master2 pcie and ddr interface %d",$time);
			       ddrintf.awaddr <= pcieintf.awaddr;
			    ddrintf.awid <= pcieintf.awid;
			    ddrintf.awvalid <= pcieintf.awvalid;
			    ddrintf.awlen <= pcieintf.awlen;
			    ddrintf.awsize <= pcieintf.awsize;
			    ddrintf.awburst <= pcieintf.awburst;
			    ddrintf.awlock <= pcieintf.awlock;
			    ddrintf.awprot <= pcieintf.awprot;
			    ddrintf.awcache <= pcieintf.awcache;
			    pcieintf.awready <= ddrintf.awready;

			    //write data channel
			     ddrintf.wdata<=pcieintf.wdata;
			     ddrintf.wstrb<=pcieintf.wstrb;
			     ddrintf.wid<=pcieintf.wid;
			     ddrintf.wlast<=pcieintf.wlast;
			     ddrintf.wvalid<=pcieintf.wvalid;
			     pcieintf.wready<=ddrintf.wready;
			    //write reponse channel
			       pcieintf.bresp<=ddrintf.bresp;
			       pcieintf.bid<=ddrintf.bid;
			       pcieintf.bvalid<=ddrintf.bvalid;
			       ddrintf.bready<=pcieintf.bready;
			    //read address channel
			    ddrintf.araddr <= pcieintf.araddr;
			    ddrintf.arid <= pcieintf.arid;
			    ddrintf.arvalid <= pcieintf.arvalid;
			    ddrintf.arlen <= pcieintf.arlen;
			    ddrintf.arsize <= pcieintf.arsize;
			    ddrintf.arburst <= pcieintf.arburst;
			    ddrintf.arlock <= pcieintf.arlock;
			    ddrintf.arprot <= pcieintf.arprot;
			    ddrintf.arcache <= pcieintf.arcache;
			    pcieintf.arready <= ddrintf.arready;

			    //read data channel 
			    pcieintf.rdata<=ddrintf.rdata;
			    pcieintf.rid<=ddrintf.rid;
			    pcieintf.rresp<=ddrintf.rresp;
			    pcieintf.rvalid<=ddrintf.rvalid;
			    pcieintf.rlast<=ddrintf.rlast;
			    ddrintf.rready<=pcieintf.rready;	
			end
			//PCIE TO SRAM 
			if(pcieintf.awaddr>=2001 && pcieintf.awaddr<=3000)begin
			       sramintf.awaddr = pcieintf.awaddr;
			    sramintf.awid = pcieintf.awid;
			    sramintf.awvalid = pcieintf.awvalid;
			    sramintf.awlen = pcieintf.awlen;
			    sramintf.awsize = pcieintf.awsize;
			    sramintf.awburst = pcieintf.awburst;
			    sramintf.awlock = pcieintf.awlock;
			    sramintf.awprot = pcieintf.awprot;
			    sramintf.awcache = pcieintf.awcache;
			    pcieintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=pcieintf.wdata;
			     sramintf.wstrb=pcieintf.wstrb;
			     sramintf.wid=pcieintf.wid;
			     sramintf.wlast=pcieintf.wlast;
			     sramintf.wvalid=pcieintf.wvalid;
			     pcieintf.wready=sramintf.wready;
			    //write reponse channel
			       pcieintf.bresp=sramintf.bresp;
			       pcieintf.bid=sramintf.bid;
			       pcieintf.bvalid=sramintf.bvalid;
			       sramintf.bready=pcieintf.bready;
			    //read address channel
			    sramintf.araddr = pcieintf.araddr;
			    sramintf.arid = pcieintf.arid;
			    sramintf.arvalid = pcieintf.arvalid;
			    sramintf.arlen = pcieintf.arlen;
			    sramintf.arsize = pcieintf.arsize;
			    sramintf.arburst = pcieintf.arburst;
			    sramintf.arlock = pcieintf.arlock;
			    sramintf.arprot = pcieintf.arprot;
			    sramintf.arcache = pcieintf.arcache;
			    pcieintf.arready = sramintf.arready;

			    //read data channel 
			    pcieintf.rdata=sramintf.rdata;
			    pcieintf.rid=sramintf.rid;
			    pcieintf.rresp=sramintf.rresp;
			    pcieintf.rvalid=sramintf.rvalid;
			    pcieintf.rlast=sramintf.rlast;
			    sramintf.rready=pcieintf.rready;	
			end
			//PROC TO CACHE
			if(procintf.awaddr>=0 && procintf.awaddr<=1000)begin
			       cacheintf.awaddr = procintf.awaddr;
			    cacheintf.awid = procintf.awid;
			    cacheintf.awvalid = procintf.awvalid;
			    cacheintf.awlen = procintf.awlen;
			    cacheintf.awsize = procintf.awsize;
			    cacheintf.awburst = procintf.awburst;
			    cacheintf.awlock = procintf.awlock;
			    cacheintf.awprot = procintf.awprot;
			    cacheintf.awcache = procintf.awcache;
			    procintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=procintf.wdata;
			     cacheintf.wstrb=procintf.wstrb;
			     cacheintf.wid=procintf.wid;
			     cacheintf.wlast=procintf.wlast;
			     cacheintf.wvalid=procintf.wvalid;
			     procintf.wready=cacheintf.wready;
			    //write reponse channel
			       procintf.bresp=cacheintf.bresp;
			       procintf.bid=cacheintf.bid;
			       procintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=procintf.bready;
			    //read address channel
			    cacheintf.araddr = procintf.araddr;
			    cacheintf.arid = procintf.arid;
			    cacheintf.arvalid = procintf.arvalid;
			    cacheintf.arlen = procintf.arlen;
			    cacheintf.arsize = procintf.arsize;
			    cacheintf.arburst = procintf.arburst;
			    cacheintf.arlock = procintf.arlock;
			    cacheintf.arprot = procintf.arprot;
			    cacheintf.arcache = procintf.arcache;
			    procintf.arready = cacheintf.arready;

			    //read data channel 
			    procintf.rdata=cacheintf.rdata;
			    procintf.rid=cacheintf.rid;
			    procintf.rresp=cacheintf.rresp;
			    procintf.rvalid=cacheintf.rvalid;
			    procintf.rlast=cacheintf.rlast;
			    cacheintf.rready=procintf.rready;	
			end
			//PROC TO DDR
			if(procintf.awaddr>=1001 && procintf.awaddr<=2000)begin 
				 ddrintf.awaddr = procintf.awaddr;
			    ddrintf.awid = procintf.awid;
			    ddrintf.awvalid = procintf.awvalid;
			    ddrintf.awlen = procintf.awlen;
			    ddrintf.awsize = procintf.awsize;
			    ddrintf.awburst = procintf.awburst;
			    ddrintf.awlock = procintf.awlock;
			    ddrintf.awprot = procintf.awprot;
			    ddrintf.awcache = procintf.awcache;
			    procintf.awready = ddrintf.awready;

			    //write data channel
			     ddrintf.wdata=procintf.wdata;
			     ddrintf.wstrb=procintf.wstrb;
			     ddrintf.wid=procintf.wid;
			     ddrintf.wlast=procintf.wlast;
			     ddrintf.wvalid=procintf.wvalid;
			     procintf.wready=ddrintf.wready;
			    //write reponse channel
			       procintf.bresp=ddrintf.bresp;
			       procintf.bid=ddrintf.bid;
			       procintf.bvalid=ddrintf.bvalid;
			       ddrintf.bready=procintf.bready;
			    //read address channel
			    ddrintf.araddr = procintf.araddr;
			    ddrintf.arid = procintf.arid;
			    ddrintf.arvalid = procintf.arvalid;
			    ddrintf.arlen = procintf.arlen;
			    ddrintf.arsize = procintf.arsize;
			    ddrintf.arburst = procintf.arburst;
			    ddrintf.arlock = procintf.arlock;
			    ddrintf.arprot = procintf.arprot;
			    ddrintf.arcache = procintf.arcache;
			    procintf.arready = ddrintf.arready;

			    //read data channel 
			    procintf.rdata=ddrintf.rdata;
			    procintf.rid=ddrintf.rid;
			    procintf.rresp=ddrintf.rresp;
			    procintf.rvalid=ddrintf.rvalid;
			    procintf.rlast=ddrintf.rlast;
			    ddrintf.rready=procintf.rready;
			end
			//PROC TP SRAM 
			if(procintf.awaddr>=2001 && procintf.awaddr<=3000)begin
			       sramintf.awaddr = procintf.awaddr;
			    sramintf.awid = procintf.awid;
			    sramintf.awvalid = procintf.awvalid;
			    sramintf.awlen = procintf.awlen;
			    sramintf.awsize = procintf.awsize;
			    sramintf.awburst = procintf.awburst;
			    sramintf.awlock = procintf.awlock;
			    sramintf.awprot = procintf.awprot;
			    sramintf.awcache = procintf.awcache;
			    procintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=procintf.wdata;
			     sramintf.wstrb=procintf.wstrb;
			     sramintf.wid=procintf.wid;
			     sramintf.wlast=procintf.wlast;
			     sramintf.wvalid=procintf.wvalid;
			     procintf.wready=sramintf.wready;
			    //write reponse channel
			       procintf.bresp=sramintf.bresp;
			       procintf.bid=sramintf.bid;
			       procintf.bvalid=sramintf.bvalid;
			       sramintf.bready=procintf.bready;
			    //read address channel
			    sramintf.araddr = procintf.araddr;
			    sramintf.arid = procintf.arid;
			    sramintf.arvalid = procintf.arvalid;
			    sramintf.arlen = procintf.arlen;
			    sramintf.arsize = procintf.arsize;
			    sramintf.arburst = procintf.arburst;
			    sramintf.arlock = procintf.arlock;
			    sramintf.arprot = procintf.arprot;
			    sramintf.arcache = procintf.arcache;
			    procintf.arready = sramintf.arready;

			    //read data channel 
			    procintf.rdata=sramintf.rdata;
			    procintf.rid=sramintf.rid;
			    procintf.rresp=sramintf.rresp;
			    procintf.rvalid=sramintf.rvalid;
			    procintf.rlast=sramintf.rlast;
			    sramintf.rready=procintf.rready;	
			end   

		  end

		  else begin 


			//USB genrate request to connect CACHE memeory 
			if((usbintf.awaddr>=0 && usbintf.awaddr<=1000 || usbintf.araddr>=0 && usbintf.araddr<=1000) && (usbintf.awid>=0 && usbintf.awid<=30 || usbintf.arid>=0 && usbintf.arid<=30) )begin 

                                if(pcie_cache_lock==0)begin 
				 if(usbintf.awlock==2)begin 
					 usb_cache_lock=1;
			    //write address channel
			    cacheintf.awaddr = usbintf.awaddr;
			    cacheintf.awid = usbintf.awid;
			    cacheintf.awvalid = usbintf.awvalid;
			    cacheintf.awlen = usbintf.awlen;
			    cacheintf.awsize = usbintf.awsize;
			    cacheintf.awburst = usbintf.awburst;
			    cacheintf.awlock = usbintf.awlock;
			    cacheintf.awprot = usbintf.awprot;
			    cacheintf.awcache = usbintf.awcache;
			    usbintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=usbintf.wdata;
			     cacheintf.wstrb=usbintf.wstrb;
			     cacheintf.wid=usbintf.wid;
			     cacheintf.wlast=usbintf.wlast;
			     cacheintf.wvalid=usbintf.wvalid;
			     usbintf.wready=cacheintf.wready;
			    //write reponse channel
			       usbintf.bresp=cacheintf.bresp;
			       usbintf.bid=cacheintf.bid;
			       usbintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=usbintf.bready;
			    //read address channel
			    cacheintf.araddr = usbintf.araddr;
			    cacheintf.arid = usbintf.arid;
			    cacheintf.arvalid = usbintf.arvalid;
			    cacheintf.arlen = usbintf.arlen;
			    cacheintf.arsize = usbintf.arsize;
			    cacheintf.arburst = usbintf.arburst;
			    cacheintf.arlock = usbintf.arlock;
			    cacheintf.arprot = usbintf.arprot;
			    cacheintf.arcache = usbintf.arcache;
			    usbintf.arready = cacheintf.arready;

			    //read data channel 
			    usbintf.rdata=cacheintf.rdata;
			    usbintf.rid=cacheintf.rid;
			    usbintf.rresp=cacheintf.rresp;
			    usbintf.rvalid=cacheintf.rvalid;
			    usbintf.rlast=cacheintf.rlast;
			    cacheintf.rready=usbintf.rready;
		    end
		    else begin //awlock other than 2  either 0 or 1 
                      //write address channel
			    cacheintf.awaddr = usbintf.awaddr;
			    cacheintf.awid = usbintf.awid;
			    cacheintf.awvalid = usbintf.awvalid;
			    cacheintf.awlen = usbintf.awlen;
			    cacheintf.awsize = usbintf.awsize;
			    cacheintf.awburst = usbintf.awburst;
			    cacheintf.awlock = usbintf.awlock;
			    cacheintf.awprot = usbintf.awprot;
			    cacheintf.awcache = usbintf.awcache;
			    usbintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=usbintf.wdata;
			     cacheintf.wstrb=usbintf.wstrb;
			     cacheintf.wid=usbintf.wid;
			     cacheintf.wlast=usbintf.wlast;
			     cacheintf.wvalid=usbintf.wvalid;
			     usbintf.wready=cacheintf.wready;
			    //write reponse channel
			       usbintf.bresp=cacheintf.bresp;
			       usbintf.bid=cacheintf.bid;
			       usbintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=usbintf.bready;
			    //read address channel
			    cacheintf.araddr = usbintf.araddr;
			    cacheintf.arid = usbintf.arid;
			    cacheintf.arvalid = usbintf.arvalid;
			    cacheintf.arlen = usbintf.arlen;
			    cacheintf.arsize = usbintf.arsize;
			    cacheintf.arburst = usbintf.arburst;
			    cacheintf.arlock = usbintf.arlock;
			    cacheintf.arprot = usbintf.arprot;
			    cacheintf.arcache = usbintf.arcache;
			    usbintf.arready = cacheintf.arready;

			    //read data channel 
			    usbintf.rdata=cacheintf.rdata;
			    usbintf.rid=cacheintf.rid;
			    usbintf.rresp=cacheintf.rresp;
			    usbintf.rvalid=cacheintf.rvalid;
			    usbintf.rlast=cacheintf.rlast;
			    cacheintf.rready=usbintf.rready;
			    if(cacheintf.rlast==1)begin 
				     usb_cache_lock=0;
				     cacheintf.rvalid=0;
			     end

		    end 
			end
		end

			//USB genrate request to connect DDR memeory 
			if(usbintf.awaddr>=1001 && usbintf.awaddr<=2000)begin 
			    ddrintf.awaddr = usbintf.awaddr;
			    ddrintf.awid = usbintf.awid;
			    ddrintf.awvalid = usbintf.awvalid;
			    ddrintf.awlen = usbintf.awlen;
			    ddrintf.awsize = usbintf.awsize;
			    ddrintf.awburst = usbintf.awburst;
			    ddrintf.awlock = usbintf.awlock;
			    ddrintf.awprot = usbintf.awprot;
			    ddrintf.awcache = usbintf.awcache;
			    usbintf.awready = ddrintf.awready;

			    //write data channel
			     ddrintf.wdata=usbintf.wdata;
			     ddrintf.wstrb=usbintf.wstrb;
			     ddrintf.wid=usbintf.wid;
			     ddrintf.wlast=usbintf.wlast;
			     ddrintf.wvalid=usbintf.wvalid;
			     usbintf.wready=ddrintf.wready;
			    //write reponse channel
			       usbintf.bresp=ddrintf.bresp;
			       usbintf.bid=ddrintf.bid;
			       usbintf.bvalid=ddrintf.bvalid;
			       ddrintf.bready=usbintf.bready;
			    //read address channel
			    ddrintf.araddr = usbintf.araddr;
			    ddrintf.arid = usbintf.arid;
			    ddrintf.arvalid = usbintf.arvalid;
			    ddrintf.arlen = usbintf.arlen;
			    ddrintf.arsize = usbintf.arsize;
			    ddrintf.arburst = usbintf.arburst;
			    ddrintf.arlock = usbintf.arlock;
			    ddrintf.arprot = usbintf.arprot;
			    ddrintf.arcache = usbintf.arcache;
			    usbintf.arready = ddrintf.arready;

			    //read data channel 
			    usbintf.rdata=ddrintf.rdata;
			    usbintf.rid=ddrintf.rid;
			    usbintf.rresp=ddrintf.rresp;
			    usbintf.rvalid=ddrintf.rvalid;
			    usbintf.rlast=ddrintf.rlast;
			    ddrintf.rready=usbintf.rready;		
	    	    end


			if(usbintf.awaddr>=2001 && usbintf.awaddr<=3000)begin
			       sramintf.awaddr = usbintf.awaddr;
			    sramintf.awid = usbintf.awid;
			    sramintf.awvalid = usbintf.awvalid;
			    sramintf.awlen = usbintf.awlen;
			    sramintf.awsize = usbintf.awsize;
			    sramintf.awburst = usbintf.awburst;
			    sramintf.awlock = usbintf.awlock;
			    sramintf.awprot = usbintf.awprot;
			    sramintf.awcache = usbintf.awcache;
			    usbintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=usbintf.wdata;
			     sramintf.wstrb=usbintf.wstrb;
			     sramintf.wid=usbintf.wid;
			     sramintf.wlast=usbintf.wlast;
			     sramintf.wvalid=usbintf.wvalid;
			     usbintf.wready=sramintf.wready;
			    //write reponse channel
			       usbintf.bresp=sramintf.bresp;
			       usbintf.bid=sramintf.bid;
			       usbintf.bvalid=sramintf.bvalid;
			       sramintf.bready=usbintf.bready;
			    //read address channel
			    sramintf.araddr = usbintf.araddr;
			    sramintf.arid = usbintf.arid;
			    sramintf.arvalid = usbintf.arvalid;
			    sramintf.arlen = usbintf.arlen;
			    sramintf.arsize = usbintf.arsize;
			    sramintf.arburst = usbintf.arburst;
			    sramintf.arlock = usbintf.arlock;
			    sramintf.arprot = usbintf.arprot;
			    sramintf.arcache = usbintf.arcache;
			    usbintf.arready = sramintf.arready;

			    //read data channel 
			    usbintf.rdata=sramintf.rdata;
			    usbintf.rid=sramintf.rid;
			    usbintf.rresp=sramintf.rresp;
			    usbintf.rvalid=sramintf.rvalid;
			    usbintf.rlast=sramintf.rlast;
			    sramintf.rready=usbintf.rready;	
			end

			//PCIE TO CACAHE
			if((pcieintf.awaddr>=0 && pcieintf.awaddr<=1000 ||pcieintf.araddr>=0 && pcieintf.araddr<=1000) && (pcieintf.awid>=31 && pcieintf.awid<=70 || pcieintf.arid>=31 && pcieintf.arid<=70))begin

				if(usb_cache_lock==0)begin 


                           if(pcieintf.awlock==2)begin 
				   pcie_cache_lock=1;
			    cacheintf.awaddr = pcieintf.awaddr;
			    cacheintf.awid = pcieintf.awid;
			    cacheintf.awvalid = pcieintf.awvalid;
			    cacheintf.awlen = pcieintf.awlen;
			    cacheintf.awsize = pcieintf.awsize;
			    cacheintf.awburst = pcieintf.awburst;
			    cacheintf.awlock = pcieintf.awlock;
			    cacheintf.awprot = pcieintf.awprot;
			    cacheintf.awcache = pcieintf.awcache;
			    pcieintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=pcieintf.wdata;
			     cacheintf.wstrb=pcieintf.wstrb;
			     cacheintf.wid=pcieintf.wid;
			     cacheintf.wlast=pcieintf.wlast;
			     cacheintf.wvalid=pcieintf.wvalid;
			     pcieintf.wready=cacheintf.wready;
			    //write reponse channel
			       pcieintf.bresp=cacheintf.bresp;
			       pcieintf.bid=cacheintf.bid;
			       pcieintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=pcieintf.bready;
			    //read address channel
			    cacheintf.araddr = pcieintf.araddr;
			    cacheintf.arid = pcieintf.arid;
			    cacheintf.arvalid = pcieintf.arvalid;
			    cacheintf.arlen = pcieintf.arlen;
			    cacheintf.arsize = pcieintf.arsize;
			    cacheintf.arburst = pcieintf.arburst;
			    cacheintf.arlock = pcieintf.arlock;
			    cacheintf.arprot = pcieintf.arprot;
			    cacheintf.arcache = pcieintf.arcache;
			    pcieintf.arready = cacheintf.arready;

			    //read data channel 
			    pcieintf.rdata=cacheintf.rdata;
			    pcieintf.rid=cacheintf.rid;
			    pcieintf.rresp=cacheintf.rresp;
			    pcieintf.rvalid=cacheintf.rvalid;
			    pcieintf.rlast=cacheintf.rlast;
			    cacheintf.rready=pcieintf.rready;
		        end
		         else begin 
			  cacheintf.awaddr = pcieintf.awaddr;
			    cacheintf.awid = pcieintf.awid;
			    cacheintf.awvalid = pcieintf.awvalid;
			    cacheintf.awlen = pcieintf.awlen;
			    cacheintf.awsize = pcieintf.awsize;
			    cacheintf.awburst = pcieintf.awburst;
			    cacheintf.awlock = pcieintf.awlock;
			    cacheintf.awprot = pcieintf.awprot;
			    cacheintf.awcache = pcieintf.awcache;
			    pcieintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=pcieintf.wdata;
			     cacheintf.wstrb=pcieintf.wstrb;
			     cacheintf.wid=pcieintf.wid;
			     cacheintf.wlast=pcieintf.wlast;
			     cacheintf.wvalid=pcieintf.wvalid;
			     pcieintf.wready=cacheintf.wready;
			    //write reponse channel
			       pcieintf.bresp=cacheintf.bresp;
			       pcieintf.bid=cacheintf.bid;
			       pcieintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=pcieintf.bready;
			    //read address channel
			    cacheintf.araddr = pcieintf.araddr;
			    cacheintf.arid = pcieintf.arid;
			    cacheintf.arvalid = pcieintf.arvalid;
			    cacheintf.arlen = pcieintf.arlen;
			    cacheintf.arsize = pcieintf.arsize;
			    cacheintf.arburst = pcieintf.arburst;
			    cacheintf.arlock = pcieintf.arlock;
			    cacheintf.arprot = pcieintf.arprot;
			    cacheintf.arcache = pcieintf.arcache;
			    pcieintf.arready = cacheintf.arready;

			    //read data channel 
			    pcieintf.rdata=cacheintf.rdata;
			    pcieintf.rid=cacheintf.rid;
			    pcieintf.rresp=cacheintf.rresp;
			    pcieintf.rvalid=cacheintf.rvalid;
			    pcieintf.rlast=cacheintf.rlast;
			    cacheintf.rready=pcieintf.rready;
		              if(cacheintf.rlast==1)
			           pcie_cache_lock=0;	      
	            end 		
			end
		end
			//PCIE TO DDR
			if(pcieintf.awaddr>=1001 && pcieintf.awaddr<=2000)begin
			//	$display("master2 pcie and ddr interface %d",$time);
			       ddrintf.awaddr <= pcieintf.awaddr;
			    ddrintf.awid <= pcieintf.awid;
			    ddrintf.awvalid <= pcieintf.awvalid;
			    ddrintf.awlen <= pcieintf.awlen;
			    ddrintf.awsize <= pcieintf.awsize;
			    ddrintf.awburst <= pcieintf.awburst;
			    ddrintf.awlock <= pcieintf.awlock;
			    ddrintf.awprot <= pcieintf.awprot;
			    ddrintf.awcache <= pcieintf.awcache;
			    pcieintf.awready <= ddrintf.awready;

			    //write data channel
			     ddrintf.wdata<=pcieintf.wdata;
			     ddrintf.wstrb<=pcieintf.wstrb;
			     ddrintf.wid<=pcieintf.wid;
			     ddrintf.wlast<=pcieintf.wlast;
			     ddrintf.wvalid<=pcieintf.wvalid;
			     pcieintf.wready<=ddrintf.wready;
			    //write reponse channel
			       pcieintf.bresp<=ddrintf.bresp;
			       pcieintf.bid<=ddrintf.bid;
			       pcieintf.bvalid<=ddrintf.bvalid;
			       ddrintf.bready<=pcieintf.bready;
			    //read address channel
			    ddrintf.araddr <= pcieintf.araddr;
			    ddrintf.arid <= pcieintf.arid;
			    ddrintf.arvalid <= pcieintf.arvalid;
			    ddrintf.arlen <= pcieintf.arlen;
			    ddrintf.arsize <= pcieintf.arsize;
			    ddrintf.arburst <= pcieintf.arburst;
			    ddrintf.arlock <= pcieintf.arlock;
			    ddrintf.arprot <= pcieintf.arprot;
			    ddrintf.arcache <= pcieintf.arcache;
			    pcieintf.arready <= ddrintf.arready;

			    //read data channel 
			    pcieintf.rdata<=ddrintf.rdata;
			    pcieintf.rid<=ddrintf.rid;
			    pcieintf.rresp<=ddrintf.rresp;
			    pcieintf.rvalid<=ddrintf.rvalid;
			    pcieintf.rlast<=ddrintf.rlast;
			    ddrintf.rready<=pcieintf.rready;	
			end
			//PCIE TO SRAM 
			if(pcieintf.awaddr>=2001 && pcieintf.awaddr<=3000)begin
			       sramintf.awaddr = pcieintf.awaddr;
			    sramintf.awid = pcieintf.awid;
			    sramintf.awvalid = pcieintf.awvalid;
			    sramintf.awlen = pcieintf.awlen;
			    sramintf.awsize = pcieintf.awsize;
			    sramintf.awburst = pcieintf.awburst;
			    sramintf.awlock = pcieintf.awlock;
			    sramintf.awprot = pcieintf.awprot;
			    sramintf.awcache = pcieintf.awcache;
			    pcieintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=pcieintf.wdata;
			     sramintf.wstrb=pcieintf.wstrb;
			     sramintf.wid=pcieintf.wid;
			     sramintf.wlast=pcieintf.wlast;
			     sramintf.wvalid=pcieintf.wvalid;
			     pcieintf.wready=sramintf.wready;
			    //write reponse channel
			       pcieintf.bresp=sramintf.bresp;
			       pcieintf.bid=sramintf.bid;
			       pcieintf.bvalid=sramintf.bvalid;
			       sramintf.bready=pcieintf.bready;
			    //read address channel
			    sramintf.araddr = pcieintf.araddr;
			    sramintf.arid = pcieintf.arid;
			    sramintf.arvalid = pcieintf.arvalid;
			    sramintf.arlen = pcieintf.arlen;
			    sramintf.arsize = pcieintf.arsize;
			    sramintf.arburst = pcieintf.arburst;
			    sramintf.arlock = pcieintf.arlock;
			    sramintf.arprot = pcieintf.arprot;
			    sramintf.arcache = pcieintf.arcache;
			    pcieintf.arready = sramintf.arready;

			    //read data channel 
			    pcieintf.rdata=sramintf.rdata;
			    pcieintf.rid=sramintf.rid;
			    pcieintf.rresp=sramintf.rresp;
			    pcieintf.rvalid=sramintf.rvalid;
			    pcieintf.rlast=sramintf.rlast;
			    sramintf.rready=pcieintf.rready;	
			end
			//PROC TO CACHE
			if(procintf.awaddr>=0 && procintf.awaddr<=1000)begin
			       cacheintf.awaddr = procintf.awaddr;
			    cacheintf.awid = procintf.awid;
			    cacheintf.awvalid = procintf.awvalid;
			    cacheintf.awlen = procintf.awlen;
			    cacheintf.awsize = procintf.awsize;
			    cacheintf.awburst = procintf.awburst;
			    cacheintf.awlock = procintf.awlock;
			    cacheintf.awprot = procintf.awprot;
			    cacheintf.awcache = procintf.awcache;
			    procintf.awready = cacheintf.awready;

			    //write data channel
			     cacheintf.wdata=procintf.wdata;
			     cacheintf.wstrb=procintf.wstrb;
			     cacheintf.wid=procintf.wid;
			     cacheintf.wlast=procintf.wlast;
			     cacheintf.wvalid=procintf.wvalid;
			     procintf.wready=cacheintf.wready;
			    //write reponse channel
			       procintf.bresp=cacheintf.bresp;
			       procintf.bid=cacheintf.bid;
			       procintf.bvalid=cacheintf.bvalid;
			       cacheintf.bready=procintf.bready;
			    //read address channel
			    cacheintf.araddr = procintf.araddr;
			    cacheintf.arid = procintf.arid;
			    cacheintf.arvalid = procintf.arvalid;
			    cacheintf.arlen = procintf.arlen;
			    cacheintf.arsize = procintf.arsize;
			    cacheintf.arburst = procintf.arburst;
			    cacheintf.arlock = procintf.arlock;
			    cacheintf.arprot = procintf.arprot;
			    cacheintf.arcache = procintf.arcache;
			    procintf.arready = cacheintf.arready;

			    //read data channel 
			    procintf.rdata=cacheintf.rdata;
			    procintf.rid=cacheintf.rid;
			    procintf.rresp=cacheintf.rresp;
			    procintf.rvalid=cacheintf.rvalid;
			    procintf.rlast=cacheintf.rlast;
			    cacheintf.rready=procintf.rready;	
			end
			//PROC TO DDR
			if(procintf.awaddr>=1001 && procintf.awaddr<=2000)begin 
				 ddrintf.awaddr = procintf.awaddr;
			    ddrintf.awid = procintf.awid;
			    ddrintf.awvalid = procintf.awvalid;
			    ddrintf.awlen = procintf.awlen;
			    ddrintf.awsize = procintf.awsize;
			    ddrintf.awburst = procintf.awburst;
			    ddrintf.awlock = procintf.awlock;
			    ddrintf.awprot = procintf.awprot;
			    ddrintf.awcache = procintf.awcache;
			    procintf.awready = ddrintf.awready;

			    //write data channel
			     ddrintf.wdata=procintf.wdata;
			     ddrintf.wstrb=procintf.wstrb;
			     ddrintf.wid=procintf.wid;
			     ddrintf.wlast=procintf.wlast;
			     ddrintf.wvalid=procintf.wvalid;
			     procintf.wready=ddrintf.wready;
			    //write reponse channel
			       procintf.bresp=ddrintf.bresp;
			       procintf.bid=ddrintf.bid;
			       procintf.bvalid=ddrintf.bvalid;
			       ddrintf.bready=procintf.bready;
			    //read address channel
			    ddrintf.araddr = procintf.araddr;
			    ddrintf.arid = procintf.arid;
			    ddrintf.arvalid = procintf.arvalid;
			    ddrintf.arlen = procintf.arlen;
			    ddrintf.arsize = procintf.arsize;
			    ddrintf.arburst = procintf.arburst;
			    ddrintf.arlock = procintf.arlock;
			    ddrintf.arprot = procintf.arprot;
			    ddrintf.arcache = procintf.arcache;
			    procintf.arready = ddrintf.arready;

			    //read data channel 
			    procintf.rdata=ddrintf.rdata;
			    procintf.rid=ddrintf.rid;
			    procintf.rresp=ddrintf.rresp;
			    procintf.rvalid=ddrintf.rvalid;
			    procintf.rlast=ddrintf.rlast;
			    ddrintf.rready=procintf.rready;
			end
			//PROC TP SRAM 
			if(procintf.awaddr>=2001 && procintf.awaddr<=3000)begin
			       sramintf.awaddr = procintf.awaddr;
			    sramintf.awid = procintf.awid;
			    sramintf.awvalid = procintf.awvalid;
			    sramintf.awlen = procintf.awlen;
			    sramintf.awsize = procintf.awsize;
			    sramintf.awburst = procintf.awburst;
			    sramintf.awlock = procintf.awlock;
			    sramintf.awprot = procintf.awprot;
			    sramintf.awcache = procintf.awcache;
			    procintf.awready = sramintf.awready;

			    //write data channel
			     sramintf.wdata=procintf.wdata;
			     sramintf.wstrb=procintf.wstrb;
			     sramintf.wid=procintf.wid;
			     sramintf.wlast=procintf.wlast;
			     sramintf.wvalid=procintf.wvalid;
			     procintf.wready=sramintf.wready;
			    //write reponse channel
			       procintf.bresp=sramintf.bresp;
			       procintf.bid=sramintf.bid;
			       procintf.bvalid=sramintf.bvalid;
			       sramintf.bready=procintf.bready;
			    //read address channel
			    sramintf.araddr = procintf.araddr;
			    sramintf.arid = procintf.arid;
			    sramintf.arvalid = procintf.arvalid;
			    sramintf.arlen = procintf.arlen;
			    sramintf.arsize = procintf.arsize;
			    sramintf.arburst = procintf.arburst;
			    sramintf.arlock = procintf.arlock;
			    sramintf.arprot = procintf.arprot;
			    sramintf.arcache = procintf.arcache;
			    procintf.arready = sramintf.arready;

			    //read data channel 
			    procintf.rdata=sramintf.rdata;
			    procintf.rid=sramintf.rid;
			    procintf.rresp=sramintf.rresp;
			    procintf.rvalid=sramintf.rvalid;
			    procintf.rlast=sramintf.rlast;
			    sramintf.rready=procintf.rready;	
			end   

		end
	end
	endtask

endclass 
