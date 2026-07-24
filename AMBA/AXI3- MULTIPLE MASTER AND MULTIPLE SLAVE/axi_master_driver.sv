//USB_DRIVER 

class usb_master_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(usb_master_driver)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction

   bit out_of_order_en;
   bit overlaping_en;
      
			  
	//getting pointed virtual interface from top module 
	virtual usb_interface.master_mod mvif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	uvm_config_db#(virtual usb_interface)::get(this,"","usbvif",mvif);
	uvm_config_db#(bit)::get(this,"","a",out_of_order_en);
	uvm_config_db#(bit)::get(this,"","b",overlaping_en);
	
	
	endfunction

	int k;
	int addr;
	int data_size_in_bytes;
	int bytes_in_each_beat;
	int offset_addr;
	int aligned_addr;
	int wstrb_bit;


	axi_tx wr_pkt[int];//achive out_of_order 


     task run_phase(uvm_phase phase);
         super.run_phase(phase);
	 forever begin 
		 @(mvif.master_drv);//1st clock 
		 //we need to get all request from sequencer 
		 seq_item_port.get_next_item(req);//gettingreq.awaddr=2 req.awlen=3  req.awsize=1 
		 //put all inormation into interface  //w.r.t channels  
		 //put data to interface //pending 
		 driver_to_interface(req);
		 //send response to sequencer 
		 seq_item_port.item_done();
	 end
	 endtask


  task driver_to_interface(axi_tx req);
	  if(req.rd==WRITE_ONLY)begin
		  if(out_of_order_en==1 || overlaping_en==1)begin 
		 //write address channel
		 if(req.awvalid==1 && req.wvalid==0)
		 write_address_channel(req);
		 //write data channel
		 if(req.wvalid==1) begin  
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);
	         end
	         end//out_of_order
		 else begin 
		 write_address_channel(req);
		 write_data_channel(req);
		 write_response_channel(req);
		 end
	 	 
	  end
	  if(req.rd==READ_ONLY)begin 
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_THEN_READ)begin 
	 
		  //write address
		  write_address_channel(req);
		  //write data chann
		  write_data_channel(req);
		  //write response channel
		  write_response_channel(req);
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_PARALLEL_READ)begin 
		  fork
			  begin
				  //write address channel
				  //write data channel
				  //write responsec channel
		 //write address channel
		 write_address_channel(req);
		 //write data channel 
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);  
			  end
		          begin 
			      //read address channel
			      //read data channel
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
		      end
	      join 
	  end
	  endtask



	  task write_address_channel(axi_tx req);

                /* case(req.awsize)
			 0:begin end
			 1:begin end
			 2:begin  //awaddr=2 awsize=2
			      //if address is  aligned  then all bytes are
				      //active 
			      req.wstrb=4'hf;// all bytes are active   
			      //if address is aunligned 1byte, 2nd or 3byte
				      //byte not 0th byte //wstrb=4'b1111
				if(req.awburst!=0)begin//INCR or WRAP then only enter inside if  
		           if(req.awaddr % (2** req.awsize) !=0)begin //unaligned address case conditon true      
			k = req.awaddr % (2**req.awsize);//2%4=2
	                 for(int i=0; i<k; i++)begin // 2 times for loop 
		           req.wstrb[i]=0;//wstrb[0]=0  wstrb[1]=0   wstrb[2] & [3]
			   //wstrb=1100     
	                  end 		    		   
			   end 
		   end
			 			  
		          end //4 bytes are active 
			 3:begin end
			 4:begin end
			 5:begin end
			 6:begin end
			 7:begin end
		 endcase*/








		  //we are sending all write address channel signals to
		  //interface 
		  //awaddr=2 awlen=3 awsize=2 awburst=1 awid=5   send all
		  //infromation interface, if awreday=0 maitaine same address
	//& control infromation untill ready come from slave 
	   mvif.master_drv.awaddr<=req.awaddr;//4   100
	   mvif.master_drv.awvalid<=1;//valid address & control information 
	   mvif.master_drv.awid<=req.awid;//5    10
	   mvif.master_drv.awlen<=req.awlen;//3   3
	   mvif.master_drv.awsize<=req.awsize;//2  2
	   mvif.master_drv.awburst<=req.awburst;
	   mvif.master_drv.awcache<=req.awcache;
	   mvif.master_drv.awprot<=req.awprot;
	   mvif.master_drv.awlock<=req.awlock;


	   //store to pkt 
	    wr_pkt[req.awid]=new();//wr_pkt[5]=new();  wr_pkt[10]=new();          12
	   wr_pkt[req.awid].awlen=req.awlen;//wr_pkt[5].awlen=3  wr_pkt[10].awlen=3        3
	   wr_pkt[req.awid].awaddr=req.awaddr;//ar_pkt[5].awaddr=4  wr_pkt[10].awaddr=100   200
	   wr_pkt[req.awid].awid=req.awid;//wr_pkt[5].awid=5    wr_pkt[10].awid=10           12
	   wr_pkt[req.awid].awsize=req.awsize ;//wr_pkt[5].awsie=2    suze=2                  2
	   wr_pkt[req.awid].awprot=req.awprot;
	   wr_pkt[req.awid].awcache=req.awcache;
	   wr_pkt[req.awid].awburst=req.awburst;
	   wr_pkt[req.awid].awlock=req.awlock;
	   wr_pkt[req.awid].wstrb= req.wstrb; //wr_pkt[5].wstrb= 4'hf    wr_pkt[10].wstrb=f   f
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.awready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	   // mvif.master_drv.awaddr<=0;
	    mvif.master_drv.awvalid<=0;
	   // mvif.master_drv.awid<=0;
	    mvif.master_drv.awlen<=0;
	    mvif.master_drv.awsize<=0;
	    mvif.master_drv.awprot<=0;
	    mvif.master_drv.awcache<=0;
	   // mvif.master_drv.awburst<=0;
	   // mvif.master_drv.awlock<=0;
	  endtask

	  task write_data_channel(axi_tx req);
		  mvif.master_drv.bready<=1;

		  //overlaping feature
		  fork
			 //st1
		 begin
		       if(overlaping_en==1)begin 
			 if(req.awvalid==1 && req.wvalid==1)
			write_address_channel(req);//overaping transaction
		       end
	              
		end

	         //st2	

	 begin
		      //wdata = 64 bit   awsize=2
		         addr = wr_pkt[req.wid].awaddr;//7   2   4

			  for(int i=0; i<=wr_pkt[req.wid].awlen; i++)begin 
                      //narrow transfer 
		      //--------------------------------------------------

                        //every data we need to control wstrb 
			   data_size_in_bytes = ($size(mvif.master_drv.wdata) / 8);// 8
			   bytes_in_each_beat = (2 ** wr_pkt[req.wid].awsize);//  4
			   offset_addr   =   addr % data_size_in_bytes;// 7 % 8 =  7    2 %8 =2    4%8   4
			   aligned_addr  = addr - (addr % bytes_in_each_beat); // 7 - (7 % 4) // 7 -3=4   2 -2 =0  0
                               //wstrb logic implenenation 
			   req.wstrb =0;
			   //if address is aligned   //addr
				   //4   wstrb=1111_0000
				   //0    wstrb=0000_1111
				   if((addr % bytes_in_each_beat) ==0)begin  //7 % 8
					   for(int j=0; j<bytes_in_each_beat; j++)begin 
						wstrb_bit = (offset_addr +j) % data_size_in_bytes;//4 5
					     req.wstrb[wstrb_bit]=1'b1;	//wstrb[4]=1  wstrb[5]=1 strb[6]=1  wstrb[7]=1
					   end
				   end
				   //unaligned addr 
				   else begin //wstrb =8'b1000_0000  8'h80   wstrb=8'b0000_1100
                                     for(int j=offset_addr; j< (aligned_addr+bytes_in_each_beat); j++)begin // 2 times for loop
		                      req.wstrb[j]=1'b1; //wstrb[7]=1  wstrb[2]=1  wstrb[3]=1
			              end 		  
			           end	
                                    			//-----------------------------	   


			
			 mvif.master_drv.wdata<=req.wdata.pop_back(); //get the data from wdwta array also delete the data from delete 
		           //temp_wdata= mif.master_drv.wdata;
			  mvif.master_drv.wvalid<=1;
			  mvif.master_drv.wid<= req.wid;
			  //w.r.t aligned unaligned ad narrow transfer 
			  mvif.master_drv.wstrb<=req.wstrb;

	$display("master driver wdata=%h  addr=%h  wstrb=%h time=%d ", mvif.master_drv.wdata, addr, mvif.master_drv.wstrb,$time);	
                          if(i==wr_pkt[req.wid].awlen) mvif.master_drv.wlast<=1;
			  wait(mvif.master_drv.wready==1);
		        @(mvif.master_drv);//if we add negedge then single write and read is proper 
                            // end				 
		     mvif.master_drv.wlast<=0;
		     mvif.master_drv.wvalid<=0;  //
		         // for(int i=0; i<(2**wr_pkt[req.wid].awsize); i++)begin //2nd beat 3rd beat 4th bat, remining beats all bytes are active 
			//	  wr_pkt[req.wid].wstrb[i]=1;
			 // end
          //   addr = (addr - (addr % num_active_bytes));

	  //   addr = addr + num_active_bytes;

	  //2
	  //4
	  //8

	  //unaligned to aligned addr 
	     addr = addr - (addr % bytes_in_each_beat);// 7 - 3 //4
	    //next beat start addr
	    addr = addr + bytes_in_each_beat;  //4 +4   8 
	  end//for

	  end
  join 

	  endtask
	  task write_response_channel(axi_tx req);
		  //we are sensing all write response channel signals to
		  //interface 
		  wait(mvif.master_drv.bvalid==1);//not true, slave not sending bvalid to master why 
		  @(mvif.master_drv);
		     mvif.master_drv.bready<=0;//we are missing non-blocking assigment  
	    mvif.master_drv.awid<=0;
	  endtask
	  task read_address_channel(axi_tx req);
		  //we are sending all read address channel signas to interfac
		  //e
           mvif.master_drv.araddr<=req.araddr;//2
	   mvif.master_drv.arvalid<=1;//valid address & control information 
	   mvif.master_drv.arid<=req.arid;//5
	   mvif.master_drv.arlen<=req.arlen;//3
	   mvif.master_drv.arsize<=req.arsize;//2
	   mvif.master_drv.arburst<=req.arburst;
	   mvif.master_drv.arcache<=req.arcache;
	   mvif.master_drv.arprot<=req.arprot;
	   mvif.master_drv.arlock<=req.arlock;
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.arready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	    //mvif.master_drv.araddr<=0;
	    mvif.master_drv.arvalid<=0;
	    //mvif.master_drv.arid<=0;
	    mvif.master_drv.arlen<=0;
	    mvif.master_drv.arsize<=0;
	    mvif.master_drv.arprot<=0;
	    mvif.master_drv.arcache<=0;
	    mvif.master_drv.arburst<=0;
	    mvif.master_drv.arlock<=0;

	  endtask
	  task read_data_channel(axi_tx req);
		  //we are sending all read data signals to interfa 
		 for(int i=0; i<=req.arlen; i++)begin 
			 mvif.master_drv.rready<=1;
			 wait(mvif.master_drv.rvalid==1);
			 @(mvif.master_drv);
			 mvif.master_drv.rready<=0;
		 end 
	  endtask

endclass 




//PCIE_MASTER


class pcie_master_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(pcie_master_driver)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction

   bit out_of_order_en;
   bit overlaping_en;
      
			  
	//getting pointed virtual interface from top module 
	virtual pcie_interface.master_mod mvif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	uvm_config_db#(virtual pcie_interface)::get(this,"","pcievif",mvif);
	uvm_config_db#(bit)::get(this,"","a",out_of_order_en);
	uvm_config_db#(bit)::get(this,"","b",overlaping_en);
	
	
	endfunction

	int k;
	int addr;
	int data_size_in_bytes;
	int bytes_in_each_beat;
	int offset_addr;
	int aligned_addr;
	int wstrb_bit;


	axi_tx wr_pkt[int];//achive out_of_order 


     task run_phase(uvm_phase phase);
         super.run_phase(phase);
	 forever begin 
		 @(mvif.master_drv);//1st clock 
		 //we need to get all request from sequencer 
		 seq_item_port.get_next_item(req);//gettingreq.awaddr=2 req.awlen=3  req.awsize=1 
		 //put all inormation into interface  //w.r.t channels  
		 //put data to interface //pending 
		 driver_to_interface(req);
		 //send response to sequencer 
		 seq_item_port.item_done();
	 end
	 endtask


  task driver_to_interface(axi_tx req);
	  if(req.rd==WRITE_ONLY)begin
		  if(out_of_order_en==1 || overlaping_en==1)begin 
		 //write address channel
		 if(req.awvalid==1 && req.wvalid==0)
		 write_address_channel(req);
		 //write data channel
		 if(req.wvalid==1) begin  
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);
	         end
	         end//out_of_order
		 else begin 
		 write_address_channel(req);
		 write_data_channel(req);
		 write_response_channel(req);
		 end
	 	 
	  end
	  if(req.rd==READ_ONLY)begin 
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_THEN_READ)begin 
	 
		  //write address
		  write_address_channel(req);
		  //write data chann
		  write_data_channel(req);
		  //write response channel
		  write_response_channel(req);
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_PARALLEL_READ)begin 
		  fork
			  begin
				  //write address channel
				  //write data channel
				  //write responsec channel
		 //write address channel
		 write_address_channel(req);
		 //write data channel 
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);  
			  end
		          begin 
			      //read address channel
			      //read data channel
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
		      end
	      join 
	  end
	  endtask



	  task write_address_channel(axi_tx req);

                /* case(req.awsize)
			 0:begin end
			 1:begin end
			 2:begin  //awaddr=2 awsize=2
			      //if address is  aligned  then all bytes are
				      //active 
			      req.wstrb=4'hf;// all bytes are active   
			      //if address is aunligned 1byte, 2nd or 3byte
				      //byte not 0th byte //wstrb=4'b1111
				if(req.awburst!=0)begin//INCR or WRAP then only enter inside if  
		           if(req.awaddr % (2** req.awsize) !=0)begin //unaligned address case conditon true      
			k = req.awaddr % (2**req.awsize);//2%4=2
	                 for(int i=0; i<k; i++)begin // 2 times for loop 
		           req.wstrb[i]=0;//wstrb[0]=0  wstrb[1]=0   wstrb[2] & [3]
			   //wstrb=1100     
	                  end 		    		   
			   end 
		   end
			 			  
		          end //4 bytes are active 
			 3:begin end
			 4:begin end
			 5:begin end
			 6:begin end
			 7:begin end
		 endcase*/








		  //we are sending all write address channel signals to
		  //interface 
		  //awaddr=2 awlen=3 awsize=2 awburst=1 awid=5   send all
		  //infromation interface, if awreday=0 maitaine same address
	//& control infromation untill ready come from slave 
	   mvif.master_drv.awaddr<=req.awaddr;//4   100
	   mvif.master_drv.awvalid<=1;//valid address & control information 
	   mvif.master_drv.awid<=req.awid;//5    10
	   mvif.master_drv.awlen<=req.awlen;//3   3
	   mvif.master_drv.awsize<=req.awsize;//2  2
	   mvif.master_drv.awburst<=req.awburst;
	   mvif.master_drv.awcache<=req.awcache;
	   mvif.master_drv.awprot<=req.awprot;
	   mvif.master_drv.awlock<=req.awlock;


	   //store to pkt 
	    wr_pkt[req.awid]=new();//wr_pkt[5]=new();  wr_pkt[10]=new();          12
	   wr_pkt[req.awid].awlen=req.awlen;//wr_pkt[5].awlen=3  wr_pkt[10].awlen=3        3
	   wr_pkt[req.awid].awaddr=req.awaddr;//ar_pkt[5].awaddr=4  wr_pkt[10].awaddr=100   200
	   wr_pkt[req.awid].awid=req.awid;//wr_pkt[5].awid=5    wr_pkt[10].awid=10           12
	   wr_pkt[req.awid].awsize=req.awsize ;//wr_pkt[5].awsie=2    suze=2                  2
	   wr_pkt[req.awid].awprot=req.awprot;
	   wr_pkt[req.awid].awcache=req.awcache;
	   wr_pkt[req.awid].awburst=req.awburst;
	   wr_pkt[req.awid].awlock=req.awlock;
	   wr_pkt[req.awid].wstrb= req.wstrb; //wr_pkt[5].wstrb= 4'hf    wr_pkt[10].wstrb=f   f
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.awready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	   // mvif.master_drv.awaddr<=0;
	    mvif.master_drv.awvalid<=0;
	  //  mvif.master_drv.awid<=0;
	    mvif.master_drv.awlen<=0;
	    mvif.master_drv.awsize<=0;
	    mvif.master_drv.awprot<=0;
	    mvif.master_drv.awcache<=0;
	    mvif.master_drv.awburst<=0;
	    mvif.master_drv.awlock<=0;
	  endtask

	  task write_data_channel(axi_tx req);
		  mvif.master_drv.bready<=1;

		  //overlaping feature
		  fork
			 //st1
		 begin
		       if(overlaping_en==1)begin 
			 if(req.awvalid==1 && req.wvalid==1)
			write_address_channel(req);//overaping transaction
		       end
	              
		end

	         //st2	

	 begin
		      //wdata = 64 bit   awsize=2
		         addr = wr_pkt[req.wid].awaddr;//7   2   4

			  for(int i=0; i<=wr_pkt[req.wid].awlen; i++)begin 
                      //narrow transfer 
		      //--------------------------------------------------

                        //every data we need to control wstrb 
			   data_size_in_bytes = ($size(mvif.master_drv.wdata) / 8);// 8
			   bytes_in_each_beat = (2 ** wr_pkt[req.wid].awsize);//  4
			   offset_addr   =   addr % data_size_in_bytes;// 7 % 8 =  7    2 %8 =2    4%8   4
			   aligned_addr  = addr - (addr % bytes_in_each_beat); // 7 - (7 % 4) // 7 -3=4   2 -2 =0  0
                               //wstrb logic implenenation 
			   req.wstrb =0;
			   //if address is aligned   //addr
				   //4   wstrb=1111_0000
				   //0    wstrb=0000_1111
				   if((addr % bytes_in_each_beat) ==0)begin  //7 % 8
					   for(int j=0; j<bytes_in_each_beat; j++)begin 
						wstrb_bit = (offset_addr +j) % data_size_in_bytes;//4 5
					     req.wstrb[wstrb_bit]=1'b1;	//wstrb[4]=1  wstrb[5]=1 strb[6]=1  wstrb[7]=1
					   end
				   end
				   //unaligned addr 
				   else begin //wstrb =8'b1000_0000  8'h80   wstrb=8'b0000_1100
                                     for(int j=offset_addr; j< (aligned_addr+bytes_in_each_beat); j++)begin // 2 times for loop
		                      req.wstrb[j]=1'b1; //wstrb[7]=1  wstrb[2]=1  wstrb[3]=1
			              end 		  
			           end	
                                    			//-----------------------------	   


			
			 mvif.master_drv.wdata<=req.wdata.pop_back(); //get the data from wdwta array also delete the data from delete 
		           //temp_wdata= mif.master_drv.wdata;
			  mvif.master_drv.wvalid<=1;
			  mvif.master_drv.wid<= req.wid;
			  //w.r.t aligned unaligned ad narrow transfer 
			  mvif.master_drv.wstrb<=req.wstrb;

	$display("master driver wdata=%h  addr=%h  wstrb=%h time=%d ", mvif.master_drv.wdata, addr, mvif.master_drv.wstrb,$time);	
                          if(i==wr_pkt[req.wid].awlen) mvif.master_drv.wlast<=1;
			  wait(mvif.master_drv.wready==1);
		        @(mvif.master_drv);//if we add negedge then single write and read is proper 
                            // end				 
		     mvif.master_drv.wlast<=0;
		     mvif.master_drv.wvalid<=0;  //
		         // for(int i=0; i<(2**wr_pkt[req.wid].awsize); i++)begin //2nd beat 3rd beat 4th bat, remining beats all bytes are active 
			//	  wr_pkt[req.wid].wstrb[i]=1;
			 // end
          //   addr = (addr - (addr % num_active_bytes));

	  //   addr = addr + num_active_bytes;

	  //2
	  //4
	  //8

	  //unaligned to aligned addr 
	     addr = addr - (addr % bytes_in_each_beat);// 7 - 3 //4
	    //next beat start addr
	    addr = addr + bytes_in_each_beat;  //4 +4   8 
	  end//for

	  end
  join 

	  endtask
	  task write_response_channel(axi_tx req);
		  //we are sensing all write response channel signals to
		  //interface 
		  wait(mvif.master_drv.bvalid==1);//not true, slave not sending bvalid to master why 
		  @(mvif.master_drv);
		     mvif.master_drv.bready<=0;//we are missing non-blocking assigment  
	    mvif.master_drv.awid<=0;
	  endtask
	  task read_address_channel(axi_tx req);
		  //we are sending all read address channel signas to interfac
		  //e
           mvif.master_drv.araddr<=req.araddr;//2
	   mvif.master_drv.arvalid<=1;//valid address & control information 
	   mvif.master_drv.arid<=req.arid;//5
	   mvif.master_drv.arlen<=req.arlen;//3
	   mvif.master_drv.arsize<=req.arsize;//2
	   mvif.master_drv.arburst<=req.arburst;
	   mvif.master_drv.arcache<=req.arcache;
	   mvif.master_drv.arprot<=req.arprot;
	   mvif.master_drv.arlock<=req.arlock;
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.arready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	  //  mvif.master_drv.araddr<=0;
	    mvif.master_drv.arvalid<=0;
	    //mvif.master_drv.arid<=0;
	    mvif.master_drv.arlen<=0;
	    mvif.master_drv.arsize<=0;
	    mvif.master_drv.arprot<=0;
	    mvif.master_drv.arcache<=0;
	    mvif.master_drv.arburst<=0;
	    mvif.master_drv.arlock<=0;

	  endtask
	  task read_data_channel(axi_tx req);
		  //we are sending all read data signals to interfa 
		 for(int i=0; i<=req.arlen; i++)begin 
			 mvif.master_drv.rready<=1;
			 wait(mvif.master_drv.rvalid==1);
			 @(mvif.master_drv);
			 mvif.master_drv.rready<=0;
		 end 
	  endtask

endclass 



//PROC_DRIVER 

class proc_master_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(proc_master_driver)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction

   bit out_of_order_en;
   bit overlaping_en;
      
			  
	//getting pointed virtual interface from top module 
	virtual proc_interface.master_mod mvif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	uvm_config_db#(virtual proc_interface)::get(this,"","procvif",mvif);
	uvm_config_db#(bit)::get(this,"","a",out_of_order_en);
	uvm_config_db#(bit)::get(this,"","b",overlaping_en);
	
	
	endfunction

	int k;
	int addr;
	int data_size_in_bytes;
	int bytes_in_each_beat;
	int offset_addr;
	int aligned_addr;
	int wstrb_bit;


	axi_tx wr_pkt[int];//achive out_of_order 


     task run_phase(uvm_phase phase);
         super.run_phase(phase);
	 forever begin 
		 @(mvif.master_drv);//1st clock 
		 //we need to get all request from sequencer 
		 seq_item_port.get_next_item(req);//gettingreq.awaddr=2 req.awlen=3  req.awsize=1 
		 //put all inormation into interface  //w.r.t channels  
		 //put data to interface //pending 
		 driver_to_interface(req);
		 //send response to sequencer 
		 seq_item_port.item_done();
	 end
	 endtask


  task driver_to_interface(axi_tx req);
	  if(req.rd==WRITE_ONLY)begin
		  if(out_of_order_en==1 || overlaping_en==1)begin 
		 //write address channel
		 if(req.awvalid==1 && req.wvalid==0)
		 write_address_channel(req);
		 //write data channel
		 if(req.wvalid==1) begin  
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);
	         end
	         end//out_of_order
		 else begin 
		 write_address_channel(req);
		 write_data_channel(req);
		 write_response_channel(req);
		 end
	 	 
	  end
	  if(req.rd==READ_ONLY)begin 
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_THEN_READ)begin 
	 
		  //write address
		  write_address_channel(req);
		  //write data chann
		  write_data_channel(req);
		  //write response channel
		  write_response_channel(req);
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
	  end
	  if(req.rd==WRITE_PARALLEL_READ)begin 
		  fork
			  begin
				  //write address channel
				  //write data channel
				  //write responsec channel
		 //write address channel
		 write_address_channel(req);
		 //write data channel 
		 write_data_channel(req);
		 //write response channel
		 write_response_channel(req);  
			  end
		          begin 
			      //read address channel
			      //read data channel
		  //read address channel
		  read_address_channel(req);
		  //read data channel
		  read_data_channel(req);
		      end
	      join 
	  end
	  endtask



	  task write_address_channel(axi_tx req);

                /* case(req.awsize)
			 0:begin end
			 1:begin end
			 2:begin  //awaddr=2 awsize=2
			      //if address is  aligned  then all bytes are
				      //active 
			      req.wstrb=4'hf;// all bytes are active   
			      //if address is aunligned 1byte, 2nd or 3byte
				      //byte not 0th byte //wstrb=4'b1111
				if(req.awburst!=0)begin//INCR or WRAP then only enter inside if  
		           if(req.awaddr % (2** req.awsize) !=0)begin //unaligned address case conditon true      
			k = req.awaddr % (2**req.awsize);//2%4=2
	                 for(int i=0; i<k; i++)begin // 2 times for loop 
		           req.wstrb[i]=0;//wstrb[0]=0  wstrb[1]=0   wstrb[2] & [3]
			   //wstrb=1100     
	                  end 		    		   
			   end 
		   end
			 			  
		          end //4 bytes are active 
			 3:begin end
			 4:begin end
			 5:begin end
			 6:begin end
			 7:begin end
		 endcase*/








		  //we are sending all write address channel signals to
		  //interface 
		  //awaddr=2 awlen=3 awsize=2 awburst=1 awid=5   send all
		  //infromation interface, if awreday=0 maitaine same address
	//& control infromation untill ready come from slave 
	   mvif.master_drv.awaddr<=req.awaddr;//4   100
	   mvif.master_drv.awvalid<=1;//valid address & control information 
	   mvif.master_drv.awid<=req.awid;//5    10
	   mvif.master_drv.awlen<=req.awlen;//3   3
	   mvif.master_drv.awsize<=req.awsize;//2  2
	   mvif.master_drv.awburst<=req.awburst;
	   mvif.master_drv.awcache<=req.awcache;
	   mvif.master_drv.awprot<=req.awprot;
	   mvif.master_drv.awlock<=req.awlock;


	   //store to pkt 
	    wr_pkt[req.awid]=new();//wr_pkt[5]=new();  wr_pkt[10]=new();          12
	   wr_pkt[req.awid].awlen=req.awlen;//wr_pkt[5].awlen=3  wr_pkt[10].awlen=3        3
	   wr_pkt[req.awid].awaddr=req.awaddr;//ar_pkt[5].awaddr=4  wr_pkt[10].awaddr=100   200
	   wr_pkt[req.awid].awid=req.awid;//wr_pkt[5].awid=5    wr_pkt[10].awid=10           12
	   wr_pkt[req.awid].awsize=req.awsize ;//wr_pkt[5].awsie=2    suze=2                  2
	   wr_pkt[req.awid].awprot=req.awprot;
	   wr_pkt[req.awid].awcache=req.awcache;
	   wr_pkt[req.awid].awburst=req.awburst;
	   wr_pkt[req.awid].awlock=req.awlock;
	   wr_pkt[req.awid].wstrb= req.wstrb; //wr_pkt[5].wstrb= 4'hf    wr_pkt[10].wstrb=f   f
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.awready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	   // mvif.master_drv.awaddr<=0;
	    mvif.master_drv.awvalid<=0;
	    mvif.master_drv.awid<=0;
	    mvif.master_drv.awlen<=0;
	    mvif.master_drv.awsize<=0;
	    mvif.master_drv.awprot<=0;
	    mvif.master_drv.awcache<=0;
	    mvif.master_drv.awburst<=0;
	    mvif.master_drv.awlock<=0;
	  endtask

	  task write_data_channel(axi_tx req);
		  mvif.master_drv.bready<=1;

		  //overlaping feature
		  fork
			 //st1
		 begin
		       if(overlaping_en==1)begin 
			 if(req.awvalid==1 && req.wvalid==1)
			write_address_channel(req);//overaping transaction
		       end
	              
		end

	         //st2	

	 begin
		      //wdata = 64 bit   awsize=2
		         addr = wr_pkt[req.wid].awaddr;//7   2   4

			  for(int i=0; i<=wr_pkt[req.wid].awlen; i++)begin 
                      //narrow transfer 
		      //--------------------------------------------------

                        //every data we need to control wstrb 
			   data_size_in_bytes = ($size(mvif.master_drv.wdata) / 8);// 8
			   bytes_in_each_beat = (2 ** wr_pkt[req.wid].awsize);//  4
			   offset_addr   =   addr % data_size_in_bytes;// 7 % 8 =  7    2 %8 =2    4%8   4
			   aligned_addr  = addr - (addr % bytes_in_each_beat); // 7 - (7 % 4) // 7 -3=4   2 -2 =0  0
                               //wstrb logic implenenation 
			   req.wstrb =0;
			   //if address is aligned   //addr
				   //4   wstrb=1111_0000
				   //0    wstrb=0000_1111
				   if((addr % bytes_in_each_beat) ==0)begin  //7 % 8
					   for(int j=0; j<bytes_in_each_beat; j++)begin 
						wstrb_bit = (offset_addr +j) % data_size_in_bytes;//4 5
					     req.wstrb[wstrb_bit]=1'b1;	//wstrb[4]=1  wstrb[5]=1 strb[6]=1  wstrb[7]=1
					   end
				   end
				   //unaligned addr 
				   else begin //wstrb =8'b1000_0000  8'h80   wstrb=8'b0000_1100
                                     for(int j=offset_addr; j< (aligned_addr+bytes_in_each_beat); j++)begin // 2 times for loop
		                      req.wstrb[j]=1'b1; //wstrb[7]=1  wstrb[2]=1  wstrb[3]=1
			              end 		  
			           end	
                                    			//-----------------------------	   


			
			 mvif.master_drv.wdata<=req.wdata.pop_back(); //get the data from wdwta array also delete the data from delete 
		           //temp_wdata= mif.master_drv.wdata;
			  mvif.master_drv.wvalid<=1;
			  mvif.master_drv.wid<= req.wid;
			  //w.r.t aligned unaligned ad narrow transfer 
			  mvif.master_drv.wstrb<=req.wstrb;

	$display("master driver wdata=%h  addr=%h  wstrb=%h time=%d ", mvif.master_drv.wdata, addr, mvif.master_drv.wstrb,$time);	
                          if(i==wr_pkt[req.wid].awlen) mvif.master_drv.wlast<=1;
			  wait(mvif.master_drv.wready==1);
		        @(mvif.master_drv);//if we add negedge then single write and read is proper 
                            // end				 
		     mvif.master_drv.wlast<=0;
		     mvif.master_drv.wvalid<=0;  //
		         // for(int i=0; i<(2**wr_pkt[req.wid].awsize); i++)begin //2nd beat 3rd beat 4th bat, remining beats all bytes are active 
			//	  wr_pkt[req.wid].wstrb[i]=1;
			 // end
          //   addr = (addr - (addr % num_active_bytes));

	  //   addr = addr + num_active_bytes;

	  //2
	  //4
	  //8

	  //unaligned to aligned addr 
	     addr = addr - (addr % bytes_in_each_beat);// 7 - 3 //4
	    //next beat start addr
	    addr = addr + bytes_in_each_beat;  //4 +4   8 
	  end//for

	  end
  join 

	  endtask
	  task write_response_channel(axi_tx req);
		  //we are sensing all write response channel signals to
		  //interface 
		  wait(mvif.master_drv.bvalid==1);//not true, slave not sending bvalid to master why 
		  @(mvif.master_drv);
		     mvif.master_drv.bready<=0;//we are missing non-blocking assigment  
	  endtask
	  task read_address_channel(axi_tx req);
		  //we are sending all read address channel signas to interfac
		  //e
           mvif.master_drv.araddr<=req.araddr;//2
	   mvif.master_drv.arvalid<=1;//valid address & control information 
	   mvif.master_drv.arid<=req.arid;//5
	   mvif.master_drv.arlen<=req.arlen;//3
	   mvif.master_drv.arsize<=req.arsize;//2
	   mvif.master_drv.arburst<=req.arburst;
	   mvif.master_drv.arcache<=req.arcache;
	   mvif.master_drv.arprot<=req.arprot;
	   mvif.master_drv.arlock<=req.arlock;
	   //we need to maitaine same address & control untill ready come from
	   //slave 
	   wait(mvif.master_drv.arready==1);//waiting untill ready come from slave 
	   @(mvif.master_drv);//2nd clock cycle 
	    mvif.master_drv.araddr<=0;
	    mvif.master_drv.arvalid<=0;
	    mvif.master_drv.arid<=0;
	    mvif.master_drv.arlen<=0;
	    mvif.master_drv.arsize<=0;
	    mvif.master_drv.arprot<=0;
	    mvif.master_drv.arcache<=0;
	    mvif.master_drv.arburst<=0;
	    mvif.master_drv.arlock<=0;

	  endtask
	  task read_data_channel(axi_tx req);
		  //we are sending all read data signals to interfa 
		 for(int i=0; i<=req.arlen; i++)begin 
			 mvif.master_drv.rready<=1;
			 wait(mvif.master_drv.rvalid==1);
			 @(mvif.master_drv);
			 mvif.master_drv.rready<=0;
		 end 
	  endtask

endclass 




