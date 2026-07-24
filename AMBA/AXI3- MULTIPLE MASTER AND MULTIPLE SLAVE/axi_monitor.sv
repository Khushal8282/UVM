//USB_MONITOR 
class usb_monitor extends uvm_monitor;
	`uvm_component_utils(usb_monitor)
	function new(string name="", uvm_component parent=this);
		super.new(name,parent);
	endfunction 

     axi_tx tx;
     bit [31:0] a [int];//associtaive array 
     bit [31:0] b [int];//associtaive array 
     bit overlaping_en;



	//tlm handel creation 
	uvm_analysis_port#(axi_tx)   mon_tlm;
// we need to pont virtual to physical interface 
       virtual usb_interface.mon_mod  mvif;

       function void build_phase(uvm_phase phase);
	       super.build_phase(phase);
	 uvm_config_db#(virtual usb_interface)::get(this,"","usbvif",mvif);
	 uvm_config_db#(bit)::get(this,"","b",overlaping_en);
         //TLM object creation 
	    mon_tlm=new("mon_tlm",this);	 
       endfunction 

 task run_phase(uvm_phase phase);
	       forever begin 
		     //  @(posedge mvif.aclk);
		       @(mvif.mon_cb)//posedge clk
			  tx=new();
            //1.write address channel
		  if(mvif.mon_cb.awvalid==1)begin 
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awready = mvif.mon_cb.awready;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awlock = mvif.mon_cb.awlock;
			  tx.awprot = mvif.mon_cb.awprot;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awcache= mvif.mon_cb.awcache;
			  tx.awburst = mvif.mon_cb.awburst;
			   a[tx.awid]=tx.awlen;
                            mon_tlm.write(tx);
		  end 
		   //2.write data channel
		  if(mvif.mon_cb.wvalid ==1 && mvif.mon_cb.wready==1)begin
		       @(mvif.mon_cb);//posedge clk
	                 for(int i=0; i<=a[mvif.mon_cb.wid]; i++)begin 
			  tx.wvalid = mvif.mon_cb.wvalid;
			  tx.wready = mvif.mon_cb.wready;
			  tx.wdata.push_back(mvif.mon_cb.wdata);
			  tx.wstrb= mvif.mon_cb.wstrb;
			  tx.wlast = mvif.mon_cb.wlast;
			  tx.wid = mvif.mon_cb.wid;
			  //write address channel 
                           if(overlaping_en==1)begin 
		          if(mvif.mon_cb.awvalid==1 )begin
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awburst = mvif.mon_cb.awburst;
			  a[tx.awid]=tx.awlen;	
		          end
	                  end
                            mon_tlm.write(tx);
		        @(mvif.mon_cb);		 
		         end	  
		  end
		   //3.write response channel
		   if(mvif.mon_cb.bvalid==1 && mvif.mon_cb.bready==1)begin 
			   tx.bvalid = mvif.mon_cb.bvalid;
			   tx.bready = mvif.mon_cb.bready;
			   tx.bresp= mvif.mon_cb.bresp;
			   tx.bid = mvif.mon_cb.bid;
                          //  mon_tlm.write(tx);
		   end
		   //4.read addresss channel
		   if(mvif.mon_cb.arvalid==1)begin 
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.arready  = mvif.mon_cb.arready; 
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arlock = mvif.mon_cb.arlock;
			  tx.arprot = mvif.mon_cb.arprot;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arcache= mvif.mon_cb.arcache;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;
                            mon_tlm.write(tx);

		   end
		   //5.read data channel 
		   if(mvif.mon_cb.rvalid==1 && mvif.mon_cb.rready==1)begin
			   for(int i=0; i<=b[tx.rid]; i++)begin 
			   tx.rvalid = mvif.mon_cb.rvalid;
			   tx.rready = mvif.mon_cb.rready; 
			   tx.rdata.push_back(mvif.mon_cb.rdata);
			   tx.rresp =  mvif.mon_cb.rresp;
			   tx.rid   = mvif.mon_cb.rid;
			   //overlaping 
			    if(overlaping_en==1)begin 
		          if(mvif.mon_cb.arvalid==1 )begin
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;	
		          end
	                  end

                            mon_tlm.write(tx);
		        @(mvif.mon_cb);		 

		        end
		   end
	 
	       end
       endtask 	

       endclass


//PCIE_MONITOR
class pcie_monitor extends uvm_monitor;
	`uvm_component_utils(pcie_monitor)
	function new(string name="", uvm_component parent=this);
		super.new(name,parent);
	endfunction 

     axi_tx tx;
     bit [31:0] a [int];//associtaive array 
     bit [31:0] b [int];//associtaive array 
     bit overlaping_en;



	//tlm handel creation 
	uvm_analysis_port#(axi_tx)   mon_tlm;
// we need to pont virtual to physical interface 
       virtual pcie_interface.mon_mod  mvif;

       function void build_phase(uvm_phase phase);
	       super.build_phase(phase);
	 uvm_config_db#(virtual pcie_interface)::get(this,"","pcievif",mvif);
	 uvm_config_db#(bit)::get(this,"","b",overlaping_en);
         //TLM object creation 
	    mon_tlm=new("mon_tlm",this);	 
       endfunction 


       //will recive all valid request and response from interface then send
       //to functional coverage and scorebord 

       task run_phase(uvm_phase phase);
	       forever begin 
		     //  @(posedge mvif.aclk);
		       @(mvif.mon_cb)//posedge clk
			  tx=new();
            //1.write address channel
		  if(mvif.mon_cb.awvalid==1)begin 
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awready = mvif.mon_cb.awready;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awlock = mvif.mon_cb.awlock;
			  tx.awprot = mvif.mon_cb.awprot;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awcache= mvif.mon_cb.awcache;
			  tx.awburst = mvif.mon_cb.awburst;
			   a[tx.awid]=tx.awlen;
                            mon_tlm.write(tx);
		  end 
		   //2.write data channel
		  if(mvif.mon_cb.wvalid ==1 && mvif.mon_cb.wready==1)begin
		       @(mvif.mon_cb);//posedge clk
	                 for(int i=0; i<=a[mvif.mon_cb.wid]; i++)begin 
			  tx.wvalid = mvif.mon_cb.wvalid;
			  tx.wready = mvif.mon_cb.wready;
			  tx.wdata.push_back(mvif.mon_cb.wdata);
			  tx.wstrb= mvif.mon_cb.wstrb;
			  tx.wlast = mvif.mon_cb.wlast;
			  tx.wid = mvif.mon_cb.wid;
			  //write address channel 
                           if(overlaping_en==1)begin 
		          if(mvif.mon_cb.awvalid==1 )begin
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awburst = mvif.mon_cb.awburst;
			  a[tx.awid]=tx.awlen;	
		          end
	                  end
                            mon_tlm.write(tx);
		        @(mvif.mon_cb);		 
		         end	  
		  end
		   //3.write response channel
		   if(mvif.mon_cb.bvalid==1 && mvif.mon_cb.bready==1)begin 
			   tx.bvalid = mvif.mon_cb.bvalid;
			   tx.bready = mvif.mon_cb.bready;
			   tx.bresp= mvif.mon_cb.bresp;
			   tx.bid = mvif.mon_cb.bid;
		   end
		   //4.read addresss channel
		   if(mvif.mon_cb.arvalid==1)begin 
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.arready  = mvif.mon_cb.arready; 
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arlock = mvif.mon_cb.arlock;
			  tx.arprot = mvif.mon_cb.arprot;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arcache= mvif.mon_cb.arcache;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;
                            mon_tlm.write(tx);

		   end
		   //5.read data channel 
		   if(mvif.mon_cb.rvalid==1 && mvif.mon_cb.rready==1)begin
			   for(int i=0; i<=b[tx.rid]; i++)begin 
			   tx.rvalid = mvif.mon_cb.rvalid;
			   tx.rready = mvif.mon_cb.rready; 
			   tx.rdata.push_back(mvif.mon_cb.rdata);
			   tx.rresp =  mvif.mon_cb.rresp;
			   tx.rid   = mvif.mon_cb.rid;
			   //overlaping 
			    if(overlaping_en==1)begin 
		          if(mvif.mon_cb.arvalid==1 )begin
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;	
		          end
	                  end

                            mon_tlm.write(tx);
		        @(mvif.mon_cb);		 

		        end
		   end
	 
	       end
       endtask 	
endclass


//PROC_mon 
class proc_monitor extends uvm_monitor;
	`uvm_component_utils(proc_monitor)
	function new(string name="", uvm_component parent=this);
		super.new(name,parent);
	endfunction 

     axi_tx tx;
     bit [31:0] a [int];//associtaive array 
     bit [31:0] b [int];//associtaive array 
     bit overlaping_en;



	//tlm handel creation 
	uvm_analysis_port#(axi_tx)   mon_tlm;
// we need to pont virtual to physical interface 
       virtual proc_interface.mon_mod  mvif;

       function void build_phase(uvm_phase phase);
	       super.build_phase(phase);
	 uvm_config_db#(virtual proc_interface)::get(this,"","procvif",mvif);
	 uvm_config_db#(bit)::get(this,"","b",overlaping_en);
         //TLM object creation 
	    mon_tlm=new("mon_tlm",this);	 
       endfunction 


       //will recive all valid request and response from interface then send
       //to functional coverage and scorebord 

       task run_phase(uvm_phase phase);
	       forever begin 
		     //  @(posedge mvif.aclk);
		     //  @(mvif.mon_cb)//posedge clk
		       @(mvif.mon_cb)//posedge clk
			  tx=new();
            //1.write address channel
		  if(mvif.mon_cb.awvalid==1)begin 
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awready = mvif.mon_cb.awready;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awlock = mvif.mon_cb.awlock;
			  tx.awprot = mvif.mon_cb.awprot;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awcache= mvif.mon_cb.awcache;
			  tx.awburst = mvif.mon_cb.awburst;
			   a[tx.awid]=tx.awlen;
                            mon_tlm.write(tx);
		  end 
		   //2.write data channel
		  if(mvif.mon_cb.wvalid ==1 && mvif.mon_cb.wready==1)begin
		      // @(mvif.mon_cb);//posedge clk
	                 for(int i=0; i<=a[mvif.mon_cb.wid]; i++)begin 
			  tx.wvalid = mvif.mon_cb.wvalid;
			  tx.wready = mvif.mon_cb.wready;
			  tx.wdata.push_back(mvif.mon_cb.wdata);
			  tx.wstrb= mvif.mon_cb.wstrb;
			  tx.wlast = mvif.mon_cb.wlast;
			  tx.wid = mvif.mon_cb.wid;
			  //write address channel 
                           if(overlaping_en==1)begin 
		          if(mvif.mon_cb.awvalid==1 )begin
			  tx.awvalid = mvif.mon_cb.awvalid;
			  tx.awaddr = mvif.mon_cb.awaddr;
			  tx.awid = mvif.mon_cb.awid;
			  tx.awlen= mvif.mon_cb.awlen;
			  tx.awsize = mvif.mon_cb.awsize;
			  tx.awburst = mvif.mon_cb.awburst;
			  a[tx.awid]=tx.awlen;	
		         end
	                  end
                            mon_tlm.write(tx);
		        @(mvif.mon_cb);			
		         end	  
		  end
		   //3.write response channel
		   if(mvif.mon_cb.bvalid==1 && mvif.mon_cb.bready==1)begin 
			   tx.bvalid = mvif.mon_cb.bvalid;
			   tx.bready = mvif.mon_cb.bready;
			   tx.bresp= mvif.mon_cb.bresp;
			   tx.bid = mvif.mon_cb.bid;
		   end
		   //4.read addresss channel
		   if(mvif.mon_cb.arvalid==1)begin 
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.arready  = mvif.mon_cb.arready; 
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arlock = mvif.mon_cb.arlock;
			  tx.arprot = mvif.mon_cb.arprot;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arcache= mvif.mon_cb.arcache;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;
                            mon_tlm.write(tx);

		   end
		   //5.read data channel 
		   if(mvif.mon_cb.rvalid==1 && mvif.mon_cb.rready==1)begin
			   for(int i=0; i<=b[tx.rid]; i++)begin 
			   tx.rvalid = mvif.mon_cb.rvalid;
			   tx.rready = mvif.mon_cb.rready; 
			   tx.rdata.push_back(mvif.mon_cb.rdata);
			   tx.rresp =  mvif.mon_cb.rresp;
			   tx.rid   = mvif.mon_cb.rid;
			   //overlaping 
			    if(overlaping_en==1)begin 
		          if(mvif.mon_cb.arvalid==1 )begin
			  tx.arvalid = mvif.mon_cb.arvalid;
			  tx.araddr = mvif.mon_cb.araddr;
			  tx.arid = mvif.mon_cb.arid;
			  tx.arlen= mvif.mon_cb.arlen;
			  tx.arsize = mvif.mon_cb.arsize;
			  tx.arburst = mvif.mon_cb.arburst;
			  b[tx.arid]=tx.arlen;	
		          end
	                  end

                            mon_tlm.write(tx);
		        @(mvif.mon_cb);		 

		        end
		   end
	 
	       end
       endtask 	
endclass

