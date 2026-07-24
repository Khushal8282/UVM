class usb_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(usb_scoreboard)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
       uvm_tlm_analysis_fifo#(axi_tx) sco_fifo;

     function void build_phase(uvm_phase phase);
      super.build_phase(phase);
        sco_fifo=new("sco_fifo",this);
    endfunction 
      axi_tx tx;
      axi_tx wr_tx[int];
      axi_tx rd_tx[int];
    int count=0;
    bit [7:0] expected_data[int];
    bit [7:0] actual_data[int];
    bit [31:0] pass_count=0;
    bit [31:0] fail_count=0;
    bit [127:0] wdata;
    bit [127:0]rdata;
    bit [31:0] wr_ptr=0;
    bit [31:0] rd_ptr=0;


     task run_phase(uvm_phase phase);
	     forever begin 
		     sco_fifo.get(tx);//we are getting all information from monitor 
		      
		     //Expected output logic
		      //we need to recive wdata w.r.t wstrb
		      //which bytes are active that only need to recive 
		      //valif write data is avilable 

                    //write address channel 
                               $display("scoreboard awid =%h time=%d",tx.awid,$time);
		    if(tx.awvalid==1 )begin 
			    wr_tx[tx.awid]=new();
                               $display("scoreboard awid =%h time=%d",tx.awid,$time);
			 wr_tx[tx.awid].awaddr =tx.awaddr; 
			 wr_tx[tx.awid].awsize =tx.awsize; 
			 wr_tx[tx.awid].awburst =tx.awburst;
		//	 $display("write address channel awid=%h",tx.awid);
		      end
			  

                      //write data channel 
		     // #10;
		      if(tx.wvalid==1 && tx.wready==1)begin  //addr=2   awlen=3     wdata=32'h11223344   wdata=32'haabbccdd   wdata=32'h12345678  wdata=32'h55667788

                               $display("scoreboard wid =%h time=%d",tx.wid,$time);
			      if(wr_tx[tx.wid].awburst !=0)begin //INCR & WRAP
			   			         
				     count=0;
				 wdata=tx.wdata.pop_front();
				
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
				      if(tx.wstrb[i]==1)begin 
	         	     expected_data[wr_tx[tx.wid].awaddr + count]  = wdata[i*8 +: 8];//master driver 
			     //ex[2]=
			     //ex[3]=
//	$display("expected_data=%h time=%d",expected_data[wr_tx[tx.wid].awaddr + count],$time);			    
		                    count=count+1;
				      end
			      end
			       wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr - (wr_tx[tx.wid].awaddr % (2** wr_tx[tx.wid].awsize));  //0 //4
					 
			 wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr + (2** wr_tx[tx.wid].awsize); 
		        // 4 +4   =8
		end//awburst

		else begin //fixed transaction 
			    count=0;
			    wdata=tx.wdata.pop_front(); 
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
	         	     expected_data[wr_ptr + count]  = wdata[i*8 +: 8];//master driver 
//	$display("expected_data=%h wr_ptr=%d",expected_data[wr_ptr + count],wr_ptr);			    
			     count=count+1;
		               end
			 wr_ptr = wr_ptr + (2** wr_tx[tx.wid].awsize);
		 end 


		      end 


		     //read address channel 
		    if(tx.arvalid==1 )begin 
			    rd_tx[tx.arid]=new();
			 rd_tx[tx.arid].araddr =tx.araddr; 
			 rd_tx[tx.arid].arsize =tx.arsize; 
			 rd_tx[tx.arid].arburst =tx.arburst;
		      end

		      if(tx.rvalid==1 && tx.rready==1)begin
			      
			      if(rd_tx[tx.rid].arburst !=0)begin //INCR or WRAP
			     //2   0
			   rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr - (rd_tx[tx.rid].araddr % (2** rd_tx[tx.rid].arsize)); 
			  count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_tx[tx.rid].araddr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  //	  $display("actual_data=%h time=%d",actual_data[rd_tx[tx.rid].araddr+count],$time);
	                  
			  if(expected_data[rd_tx[tx.rid].araddr + count] == actual_data[rd_tx[tx.rid].araddr+count])begin
   $display("USB SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr + count],actual_data[rd_tx[tx.rid].araddr+count]);

     pass_count=pass_count+1;
     end

     else begin
   $display("USB SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr+count],actual_data[rd_tx[tx.rid].araddr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr + (2** rd_tx[tx.rid].arsize); 

		      end //arburst



	      else begin //fixed transaction 
		       count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_ptr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  			//  $display("actual_data=%h time=%d rd_ptr=%d",actual_data[rd_ptr+count],$time,rd_ptr);
	                  
			  if(expected_data[rd_ptr + count] == actual_data[rd_ptr+count])begin
    $display("USB SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_ptr + count],actual_data[rd_ptr+count]);

     pass_count=pass_count+1;
     end

     else begin
   $display("USB SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_ptr+count],actual_data[rd_ptr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_ptr = rd_ptr + (2** rd_tx[tx.rid].arsize); 


	      end//fixed 

	      end//rvalid & rready

		     
		     //Recive actual output from slave driver 
		     
		     //compare expected and actual same or not
		     $display("USB pass count=%d fail_count=%d", pass_count, fail_count);
	     end//forrver 
     endtask    
          

endclass




//pcie_sco 
class pcie_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(pcie_scoreboard)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
       uvm_tlm_analysis_fifo#(axi_tx) sco_fifo;

     function void build_phase(uvm_phase phase);
      super.build_phase(phase);
        sco_fifo=new("sco_fifo",this);
    endfunction 
      axi_tx tx;
      axi_tx wr_tx[int];
      axi_tx rd_tx[int];
    int count=0;
    bit [7:0] expected_data[int];
    bit [7:0] actual_data[int];
    bit [31:0] pass_count=0;
    bit [31:0] fail_count=0;
    bit [511:0] wdata;
    bit [511:0]rdata;
    bit [31:0] wr_ptr=0;
    bit [31:0] rd_ptr=0;


     task run_phase(uvm_phase phase);
	     forever begin 
		     sco_fifo.get(tx);//we are getting all information from monitor 
		      
		     //Expected output logic
		      //we need to recive wdata w.r.t wstrb
		      //which bytes are active that only need to recive 
		      //valif write data is avilable 

                    //write address channel 
		    if(tx.awvalid==1)begin 
			    wr_tx[tx.awid]=new();
			 wr_tx[tx.awid].awaddr =tx.awaddr; 
			 wr_tx[tx.awid].awsize =tx.awsize; 
			 wr_tx[tx.awid].awburst =tx.awburst;
		//	 $display("write address channel awid=%h",tx.awid);
		      end
			  

                      //write data channel 
		     // #10;
		      if(tx.wvalid==1 && tx.wready==1)begin  //addr=2   awlen=3     wdata=32'h11223344   wdata=32'haabbccdd   wdata=32'h12345678  wdata=32'h55667788


			      if(wr_tx[tx.wid].awburst !=0)begin //INCR & WRAP
			   			         
				     count=0;
				 wdata=tx.wdata.pop_front();
				
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
				      if(tx.wstrb[i]==1)begin 
	         	     expected_data[wr_tx[tx.wid].awaddr + count]  = wdata[i*8 +: 8];//master driver 
			     //ex[2]=
			     //ex[3]=
//	$display("expected_data=%h time=%d",expected_data[wr_tx[tx.wid].awaddr + count],$time);			    
		                    count=count+1;
				      end
			      end
			       wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr - (wr_tx[tx.wid].awaddr % (2** wr_tx[tx.wid].awsize));  //0 //4
					 
			 wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr + (2** wr_tx[tx.wid].awsize); 
		        // 4 +4   =8
		end//awburst

		else begin //fixed transaction 
			    count=0;
			    wdata=tx.wdata.pop_front(); 
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
	         	     expected_data[wr_ptr + count]  = wdata[i*8 +: 8];//master driver 
//	$display("expected_data=%h wr_ptr=%d",expected_data[wr_ptr + count],wr_ptr);			    
			     count=count+1;
		               end
			 wr_ptr = wr_ptr + (2** wr_tx[tx.wid].awsize);
		 end 


		      end 


		     //read address channel 
		    if(tx.arvalid==1 )begin 
			    rd_tx[tx.arid]=new();
			 rd_tx[tx.arid].araddr =tx.araddr; 
			 rd_tx[tx.arid].arsize =tx.arsize; 
			 rd_tx[tx.arid].arburst =tx.arburst;
		      end

		      if(tx.rvalid==1 && tx.rready==1)begin
			      
			      if(rd_tx[tx.rid].arburst !=0)begin //INCR or WRAP
			     //2   0
			   rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr - (rd_tx[tx.rid].araddr % (2** rd_tx[tx.rid].arsize)); 
			  count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_tx[tx.rid].araddr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  //	  $display("actual_data=%h time=%d",actual_data[rd_tx[tx.rid].araddr+count],$time);
	                  
			  if(expected_data[rd_tx[tx.rid].araddr + count] == actual_data[rd_tx[tx.rid].araddr+count])begin
 //  $display("PCIE SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr + count],actual_data[rd_tx[tx.rid].araddr+count]);

     pass_count=pass_count+1;
     end

     else begin
 //  $display("PCIE SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr+count],actual_data[rd_tx[tx.rid].araddr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr + (2** rd_tx[tx.rid].arsize); 

		      end //arburst



	      else begin //fixed transaction 
		       count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_ptr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  			//  $display("actual_data=%h time=%d rd_ptr=%d",actual_data[rd_ptr+count],$time,rd_ptr);
	                  
			  if(expected_data[rd_ptr + count] == actual_data[rd_ptr+count])begin
 //   $display("PCIE SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_ptr + count],actual_data[rd_ptr+count]);

     pass_count=pass_count+1;
     end

     else begin
 //  $display("PCIE SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_ptr+count],actual_data[rd_ptr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_ptr = rd_ptr + (2** rd_tx[tx.rid].arsize); 


	      end//fixed 

	      end//rvalid & rready

		     
		     //Recive actual output from slave driver 
		     
		     //compare expected and actual same or not
		     $display("PCIE pass count=%d fail_count=%d", pass_count, fail_count);
	     end//forrver 
     endtask    
          

endclass

  
//proc scoreboard
class proc_scoreboard extends uvm_scoreboard;
	`uvm_component_utils(proc_scoreboard)
	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
	endfunction 
       uvm_tlm_analysis_fifo#(axi_tx) sco_fifo;

     function void build_phase(uvm_phase phase);
      super.build_phase(phase);
        sco_fifo=new("sco_fifo",this);
    endfunction 
      axi_tx tx;
      axi_tx wr_tx[int];
      axi_tx rd_tx[int];
    int count=0;
    bit [7:0] expected_data[int];
    bit [7:0] actual_data[int];
    bit [31:0] pass_count=0;
    bit [31:0] fail_count=0;
    bit [255:0] wdata;
    bit [255:0]rdata;
    bit [31:0] wr_ptr=0;
    bit [31:0] rd_ptr=0;


     task run_phase(uvm_phase phase);
	     forever begin 
		     sco_fifo.get(tx);//we are getting all information from monitor 
		      
		     //Expected output logic
		      //we need to recive wdata w.r.t wstrb
		      //which bytes are active that only need to recive 
		      //valif write data is avilable 

                    //write address channel 
		    if(tx.awvalid==1)begin 
			    wr_tx[tx.awid]=new();
			 wr_tx[tx.awid].awaddr =tx.awaddr; 
			 wr_tx[tx.awid].awsize =tx.awsize; 
			 wr_tx[tx.awid].awburst =tx.awburst;
		//	 $display("write address channel awid=%h",tx.awid);
		      end
			  

                      //write data channel 
		     // #10;
		      if(tx.wvalid==1 && tx.wready==1)begin  //addr=2   awlen=3     wdata=32'h11223344   wdata=32'haabbccdd   wdata=32'h12345678  wdata=32'h55667788


			      if(wr_tx[tx.wid].awburst !=0)begin //INCR & WRAP
			   			         
				     count=0;
				 wdata=tx.wdata.pop_front();
				
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
				      if(tx.wstrb[i]==1)begin 
	         	     expected_data[wr_tx[tx.wid].awaddr + count]  = wdata[i*8 +: 8];//master driver 
			     //ex[2]=
			     //ex[3]=
//	$display("expected_data=%h time=%d",expected_data[wr_tx[tx.wid].awaddr + count],$time);			    
		                    count=count+1;
				      end
			      end
			       wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr - (wr_tx[tx.wid].awaddr % (2** wr_tx[tx.wid].awsize));  //0 //4
					 
			 wr_tx[tx.wid].awaddr = wr_tx[tx.wid].awaddr + (2** wr_tx[tx.wid].awsize); 
		        // 4 +4   =8
		end//awburst

		else begin //fixed transaction 
			    count=0;
			    wdata=tx.wdata.pop_front(); 
			      for(int i=0; i< ($size(wdata)/8) ; i++)begin
	         	     expected_data[wr_ptr + count]  = wdata[i*8 +: 8];//master driver 
//	$display("expected_data=%h wr_ptr=%d",expected_data[wr_ptr + count],wr_ptr);			    
			     count=count+1;
		               end
			 wr_ptr = wr_ptr + (2** wr_tx[tx.wid].awsize);
		 end 


		      end 


		     //read address channel 
		    if(tx.arvalid==1 )begin 
			    rd_tx[tx.arid]=new();
			 rd_tx[tx.arid].araddr =tx.araddr; 
			 rd_tx[tx.arid].arsize =tx.arsize; 
			 rd_tx[tx.arid].arburst =tx.arburst;
		      end

		      if(tx.rvalid==1 && tx.rready==1)begin
			      
			      if(rd_tx[tx.rid].arburst !=0)begin //INCR or WRAP
			     //2   0
			   rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr - (rd_tx[tx.rid].araddr % (2** rd_tx[tx.rid].arsize)); 
			  count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_tx[tx.rid].araddr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  //	  $display("actual_data=%h time=%d",actual_data[rd_tx[tx.rid].araddr+count],$time);
	                  
			  if(expected_data[rd_tx[tx.rid].araddr + count] == actual_data[rd_tx[tx.rid].araddr+count])begin
  // $display("PROC SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr + count],actual_data[rd_tx[tx.rid].araddr+count]);

     pass_count=pass_count+1;
     end

     else begin
  // $display("PROC SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_tx[tx.rid].araddr+count],actual_data[rd_tx[tx.rid].araddr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_tx[tx.rid].araddr = rd_tx[tx.rid].araddr + (2** rd_tx[tx.rid].arsize); 

		      end //arburst



	      else begin //fixed transaction 
		       count=0; 
			   rdata=tx.rdata.pop_front(); //32'h11220000
                        for(int i=0; i<(2** rd_tx[tx.rid].arsize); i++)begin 
			  actual_data[rd_ptr+count]=rdata[i*8 +:8];//rdata from slave driver 
			  			//  $display("actual_data=%h time=%d rd_ptr=%d",actual_data[rd_ptr+count],$time,rd_ptr);
	                  
			  if(expected_data[rd_ptr + count] == actual_data[rd_ptr+count])begin
  //  $display("PROC SCOREBOARD PASS EXPECTED=%h  Actual=%h", expected_data[rd_ptr + count],actual_data[rd_ptr+count]);

     pass_count=pass_count+1;
     end

     else begin
  // $display("PROC SCOREBOARD FAIL EXPECTED=%h  Actual=%h", expected_data[rd_ptr+count],actual_data[rd_ptr+count]);
    fail_count= fail_count+1;
    end

                          count=count+1;
		        end
			 rd_ptr = rd_ptr + (2** rd_tx[tx.rid].arsize); 


	      end//fixed 

	      end//rvalid & rready

		     
		     //Recive actual output from slave driver 
		     
		     //compare expected and actual same or not
		     $display("PROC pass count=%d fail_count=%d", pass_count, fail_count);
	     end//forrver 
     endtask    
          

endclass


