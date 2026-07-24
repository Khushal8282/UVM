

//which all signals from slave those signals only we will allocate values
//inside slave driver, master signals we can allocate values 
class cache_slave_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(cache_slave_driver)
	function new(string name="", uvm_component parent); 
		super.new(name,parent);
	endfunction 
	//getting pointed virtual interface from top module 
	virtual cache_interface.slave_mod svif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	if(!uvm_config_db#(virtual cache_interface)::get(this,"","cachevif",svif))
		`uvm_fatal(get_full_name,"FATAL  ERROR SLAVE DRIVER");	
	endfunction

  axi_tx wr_tx[int];//wr_tx[5]  wr_tx[10]
  axi_tx rd_tx[int];
  bit [31:0] exclusive_acess[int];
  int count;
  bit [7:0] byte_count; //mainly used to temp_size/8
  reg [7:0] response_id;//mainly used copy write data id to response id
  bit [7:0] temp_read_id;//mainly used to store read first id 
  int temp_size;//mainly used to store total size of wdata 

  int k;
  bit [31:0] wrap_boundry_addr;
  bit [31:0] upper_boundry_addr;
  int read_k;
  bit [31:0] read_wrap_boundry_addr;
  bit [31:0] read_upper_boundry_addr;
  bit [1:0] temp_bresp;
  bit wr_master1;
  bit wr_master2;
  bit wr_master3;
  bit rd_master1;
  bit rd_master2;
  bit rd_master3;
  bit exclusive_failed;
  bit [31:0] temp_addr;
  bit mem_en=1;
  bit [1:0] address_range;

  int wr_ptr=0;
  int rd_ptr=0;
  //create memeory 
  reg [7:0] mem [10000];//mem[0]  mem[1]  mem[2]

  //each byte of data  have diffrent address
  

//ACTUAL AXI opertion
	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever begin 
			@(svif.slave_drv);//t1, t2,t3,t8
			//we will check every postive edge of the clock reset
			//signals if reset=0  all outputs moving to unknown
		        //state or  if  1 w.r.t inputs output will work 
				if(svif.slave_drv.aresetn==0)begin  //SLAVE DRIVER IS NOT WORKING STATE 
					svif.slave_drv.awready<=1'bx;
					svif.slave_drv.wready<=1'bx;
					svif.slave_drv.bresp<=2'bxx;
					svif.slave_drv.bid<=4'bxxxx;
					svif.slave_drv.bvalid<=1'bx;
					svif.slave_drv.arready<=1'bx;
					svif.slave_drv.rdata<=0;
					svif.slave_drv.rvalid<=1'bx;
					svif.slave_drv.rlast<=1'bx;
					svif.slave_drv.rid<=4'bxxxx;
					svif.slave_drv.rresp<=2'bxx;
					for(int i=0; i<10000; i++)begin 
						mem[i]=0;
					end
		      //  foreach (svif.slave_drv.wdata[j])   if (j % 8 == 0) byte_count++;

				end

				else begin //svif.slave_drv.aresetn=1  SLAVE DRIVER WORKING STATE 

	//STEP1:				

					//when master not sending valid
					//request that time slave also not
					//ready to recive like that request 
				//1.write addressc channel
				if(svif.slave_drv.awvalid==0) //master is not sending valid address & control signals infomation
					svif.slave_drv.awready<=0;//slave also not ready to recive request
				//2.write data channel 
			        if(svif.slave_drv.wvalid==0)//master is not sending valid data
				        mem_en=1;	
					svif.slave_drv.wready<=0; //slave also not ready to recive data 

				//3.write response channel
				if(svif.slave_drv.bready==0) //master is not ready to recive response 
					svif.slave_drv.bvalid<=0;//slave also not send response 
				//4.read address channel
				if(svif.slave_drv.arvalid==0)//master is not sending valid read address & control signals information 
					svif.slave_drv.arready<=0;//slave also not ready to recive read address & control information from master 
				//5.read data channel
				if(svif.slave_drv.rready==0)//master is not ready to recive data and response 
					svif.slave_drv.rvalid<=0;//slave also not send data and response to master 
				//when master is ready to recive then only
				//slave will send otherwise slave connected
				//someother master (which master is ready)
	
    //STEP2: Master sending valid infomation or master ready recive
    //information from slave
    


 //awaddr=0  awid=5  awlen=3  awsize=2 awburst=1 awcache=0 awprot=0 awlock=0
 //awvlaid=1    -first clock cycle 
 //
 //awaddr=22   awid=10   awlen=3  awsize=2   awburst=1  awprot=0   awlock=0
 //awcache=0  awvalid=1  -- 2nd clock cycle


 fork

       //1.write address channel
       if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       temp_bresp=0;
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx  wr_tx[5]=new();  wr_tx[10]=new()
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[5].awaddr=5  wr_tx[10].awaddr=20
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[5].awlen=3      wr_tx[10].awlen=0
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[5].awsize=2   wr_tx[10].awsize=2
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[5].awcacahe=0  wr_tx[10].awcacahe=0
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[5].awprot=0      wr_tx[10].awprot=0
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[5].awlock=0      wr_tx[10].awlock=0
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[5].awburst=1  wr_tx[10].awburst=1
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[5].awid=5          wr_tx[10].awid=10
	       
       end



 


  //master sending first beat data at 2nd clock and second beat data at 3rd
  //clockc awlen=1
       //2.write data channel
       if(svif.slave_drv.wvalid==1)begin //master sending valid data //2nd clock cyle 
	       svif.slave_drv.wready<=1;//slave also ready to recive request
			temp_size=$size(svif.slave_drv.wdata);

			//wdata=64 bit  awsize=2 32 bits   wstrb 8bit
			//= 00001111

			byte_count=temp_size/8 ;
//0- FIXED TRANSACTION 
//1- INCRIMENT TRANSACTION 
//2- WRAP TRANSACTION 


                 @( svif.slave_drv);// temp solution 
//----------------------------------------------------------------------
        //FIXED TRANSACTION 

 if(wr_tx[svif.slave_drv.wid].awburst==0)begin 

    case(wr_tx[svif.slave_drv.wid].awprot)
          3'b000:begin 
	           temp_bresp=2'b10;//slave error 
	         end
           3'b001:begin 		 


	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t3, t4, t5, t6th  
  $display("FIXED WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin
				       //FIXED TRANSACTION not depends on
				       //wstrb	
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr +(2** wr_tx[svif.slave_drv.wid].awsize) ;        
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				     

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
		             end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
					      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				    
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for
	end//case 2'b001


      3'b010:begin 
	           temp_bresp=2'b10;//slave error 
            end

	    3'b011:begin 
	           temp_bresp=2'b10;//slave error 
                end
              3'b100:begin 
	           temp_bresp=2'b10;//slave error 
	         end

		 3'b101:begin
                            //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t3, t4, t5, t6th  
  $display("FIXED WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin
				       //FIXED TRANSACTION not depends on
				       //wstrb	
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr +(2** wr_tx[svif.slave_drv.wid].awsize) ;        
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				     

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
		             end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
					      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				    
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

	             end 

		     3'b110:begin
			    temp_bresp=2'b10; 
	     end     
	          3'b111:begin 
			    temp_bresp=2'b10; 
		      end

	      endcase  



		 //3.write response channel
              
           end//awburst


//-----------------------------------------------------------------------	      
	   //INCRIMENT TRANSACTIOn   2.5 k lines 2.5k lines    2.5k lines 7.5k
	   //15k
	   if(wr_tx[svif.slave_drv.wid].awburst==1)begin 

	case(wr_tx[svif.slave_drv.wid].awprot)

              3'b000:begin
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
	      end
	      end
	      3'b001:begin
		      //awaddr=4500
		     
		      if( wr_tx[svif.slave_drv.wid].awaddr < 4096)begin //first 4KB 
			      address_range=1;
		      end
		      else if(wr_tx[svif.slave_drv.wid].awaddr >= 4096 && wr_tx[svif.slave_drv.wid].awaddr < 8189)begin //2nd 4KB 
			       address_range=2;
		       end
		      
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3

			         

		      if(mem_en==1)begin 

                 @( svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("INCRIMENT WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h time=%d", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb, $time);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
			
                              
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
 
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



                       // $display("byte_cnt=%d",byte_count);
		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
       

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
			 temp_addr = wr_tx[svif.slave_drv.wid].awaddr + ((2** wr_tx[svif.slave_drv.wid].awsize) -1);
			 $display("address range=%d temp_addr=%h",address_range, temp_addr);
			   if(address_range==1)begin 
				   if(temp_addr>=4096)
					   temp_bresp=2'b10;//slaverrror 
			   end

			   if(address_range==2)begin 
				     if(temp_addr>=8190)
					     temp_bresp=2'b10;//slaverror
			     end

      

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 

			   temp_addr = wr_tx[svif.slave_drv.wid].awaddr + ((2** wr_tx[svif.slave_drv.wid].awsize) -1);
			   if(address_range==1)begin 
				   if(temp_addr>=4096)
					   temp_bresp=2'b10;//slaverrror 
			   end

			   if(address_range==2)begin 
				     if(temp_addr>=8190)
					     temp_bresp=2'b10;//slaverror
			     end

		        
      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
		  wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	
                       				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
        
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=temp_bresp; 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		    end//mem_en    		     	       
         	end //for
		//mem_en=1;

	      end
	      3'b010:begin
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
	      end
	      end
	      3'b011:begin
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
	      end
	      end
	      3'b100:begin 
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
	      end
      end
               3'b101:begin
		       
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

		      if(mem_en==1)begin 

                 @( svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("INCRIMENT WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h time=%d", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb, $time);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
			
                              
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
 
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



                       // $display("byte_cnt=%d",byte_count);
		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
       

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
		  wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	
                       				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
        
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=temp_bresp; 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		    end//mem_en    		     	       
         	end //for
		//mem_en=1;

	       end
	       3'b110:begin
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
	      end
	       end
	       3'b111:begin
              if(svif.slave_drv.wlast==1)begin //last beat of data 
		      svif.slave_drv.bresp<=2'b10;
		      svif.slave_drv.bvalid<=1;
		      svif.slave_drv.bid<=svif.slave_drv.wid;
                      

	      end
	       end
       endcase 

		 //3.write response channel
              
           end//awburst



//----------------------------------------------------------------------------------------------------


   //WRAP TRASNACTION 
   
	   if(wr_tx[svif.slave_drv.wid].awburst==2)begin 

              //step1 : if address is aligned then only enter inside
		  if(wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(wr_tx[svif.slave_drv.wid].awlen== 1 || wr_tx[svif.slave_drv.wid].awlen== 3 || wr_tx[svif.slave_drv.wid].awlen== 7 || wr_tx[svif.slave_drv.wid].awlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        k= (wr_tx[svif.slave_drv.wid].awaddr) / ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

		wrap_boundry_addr = k * ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         upper_boundry_addr= wrap_boundry_addr + ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;



   case(wr_tx[svif.slave_drv.wid].awprot)
	   3'b000:begin
		   temp_bresp=2'b10;
	   end
	   3'b001:begin
		    //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("WRAP WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
                         //wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (temp_variable/8);
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);

			//when start is equals to upper_boundry address, start
			//address wrap add4ess  
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 0+4 =4   8  12  , 24	 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for
 
   end
           3'b010:begin 
		   temp_bresp=2'b10;
   end
           3'b011:begin
		   temp_bresp=2'b10;
	   end
	   3'b100:begin 
		   temp_bresp=2'b10;
   end
           3'b101:begin 
	     //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("WRAP WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
                         //wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (temp_variable/8);
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);

			//when start is equals to upper_boundry address, start
			//address wrap add4ess  
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 0+4 =4   8  12  , 24	 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

   end
           3'b110:begin 
		   temp_bresp=2'b10;
	    end
	    3'b111:begin 
		   temp_bresp=2'b10;
    end 
   endcase



	     
		 //3.write response channel
		 //
            end//awlen
	    else //if number beats otherthan 2,4,8 & 16 
		    temp_bresp<=2'b10;//slave error 
	 end//aligned address check 
	    else //wrap with unaligned address 
		    temp_bresp<=2'b10;//slave error 


	   // if(temp_bresp==2'b10)begin 
		    if(svif.slave_drv.wlast==1)begin
                svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=temp_bresp;//slave error response 
	       svif.slave_drv.bid<=svif.slave_drv.wid;
      // end
end       
              
           end//awburst

	end  //wvalid //

      			
 
            

//READ OPERTION 

       //4.read address channel   //st
       if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[5]=2    rd_tx[10]= 20
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
       end

  //   araddr=2  arsize=2  arlen=3   arburst
  //
  //
        //5.read data channel				
       if(svif.slave_drv.rready==1)begin //master is ready to recive read data or response    //st2
	       svif.slave_drv.rvalid<=1;//slave also ready to send rdata and response


	       if(rd_tx.size()>0)begin //if some read address is avilable then only need to send read data 
		       rd_tx.first(temp_read_id);
//-----------------------------------------

            //FIXED TRANSACTIOn 		       
                if(rd_tx[temp_read_id].arburst==0)begin  //rd_tx[5].arburst
		
              case(rd_tx[temp_read_id].arprot)
		      3'b000:begin
			      svif.slave_drv.rresp<=2'b10;
		      end
		      3'b001:begin
			      //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin  
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		  end

		       1:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		         end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active    
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
                         end 
		       3:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       6:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       7:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
    
  $display(" FIXED  READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_ptr = rd_ptr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
 
	      end
	               3'b010:begin 
			      svif.slave_drv.rresp<=2'b10;
		        end

			3'b011:begin 
			      svif.slave_drv.rresp<=2'b10;
		end
		     3'b100:begin 
			      svif.slave_drv.rresp<=2'b10;
		        end
			 3'b101:begin 
			  //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin  
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		  end

		       1:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		         end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active    
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
                         end 
		       3:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       6:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       7:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
    
  $display(" FIXED  READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_ptr = rd_ptr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop

		 end

		     3'b110:begin 
			      svif.slave_drv.rresp<=2'b10;
		        end 
			3'b111:begin 
			      svif.slave_drv.rresp<=2'b10;
		end 
	      endcase
	                    end //burst


//---------------------------------------------------------------------------------------
	       //INCRIMENT TRANSACTION 
	       if(rd_tx[temp_read_id].arburst==1)begin  //rd_tx[5].arburst
      case(rd_tx[temp_read_id].arprot)
	      3'b000:begin
		      svif.slave_drv.rresp<=2'b10;
	      end
	      3'b001:begin
		      //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       1:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;

		         end 
		       3:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end
	       endcase 
    
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
 
      end
             3'b010:begin 
		      svif.slave_drv.rresp<=2'b10;
	      end
	      3'b011:begin 
		      svif.slave_drv.rresp<=2'b10;
      end
               3'b100:begin 
		      svif.slave_drv.rresp<=2'b10;
       end
             3'b101:begin 
	      //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       1:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;

		         end 
		       3:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end
	       endcase 
    
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop

     end
              3'b110:begin 
		      svif.slave_drv.rresp<=2'b10;
      end
            3'b111:begin 
		      svif.slave_drv.rresp<=2'b10;
    end 
      endcase

	                    end //burst




    //WRAP READ TRANSACTION  
	       if(rd_tx[temp_read_id].arburst==2)begin  //rd_tx[5].arburst
             //step1
	     //step2
	     //step3
	     //step4
	     //step1 : if address is aligned then only enter inside
		  if(rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(rd_tx[temp_read_id].arlen== 1 || rd_tx[temp_read_id].arlen== 3 || rd_tx[temp_read_id].arlen== 7 || rd_tx[temp_read_id].arlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        read_k= (rd_tx[temp_read_id].araddr) / ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

		read_wrap_boundry_addr = read_k * ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         read_upper_boundry_addr= read_wrap_boundry_addr + ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

       case(rd_tx[temp_read_id].arprot)
	       3'b000:begin 
	       svif.slave_drv.rresp<=2'b10;
       end
              3'b001:begin
		      //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin 
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       1:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();    
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       3:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8
                        //any beat start address is equals to upper boundry
			//address, start address move to wrap boundry addr
			if(rd_tx[temp_read_id].araddr == read_upper_boundry_addr)
				 rd_tx[temp_read_id].araddr= read_wrap_boundry_addr;

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
 
	       end
	       3'b010:begin 
	       svif.slave_drv.rresp<=2'b10;
       end
                3'b011:begin
	       svif.slave_drv.rresp<=2'b10;
		end
		3'b100:begin 
	       svif.slave_drv.rresp<=2'b10;
	end
	       3'b101:begin 
	        //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin 
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       1:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();    
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       3:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8
                        //any beat start address is equals to upper boundry
			//address, start address move to wrap boundry addr
			if(rd_tx[temp_read_id].araddr == read_upper_boundry_addr)
				 rd_tx[temp_read_id].araddr= read_wrap_boundry_addr;

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop

       end
            3'b110:begin 
	       svif.slave_drv.rresp<=2'b10;
    end
         3'b111:begin 
	       svif.slave_drv.rresp<=2'b10;
 end 
       endcase

	             end//2,4,8 & 16 beats of data 
       else 
	         svif.slave_drv.rresp<=2'b10;//slave error 
       end//aligned address
       else 
	       svif.slave_drv.rresp<=2'b10;//slave error 
              svif.slave_drv.rid<=temp_read_id;
              end //burst







	      rd_tx.delete(temp_read_id);//delete id 5 information from array 
      end//rd_tx size end 


       end//rready 



 //---------------------------------------------------------      

//exclusive read // we storing read address to one array w.r.t arid //arid=5
//araddr=10
       if(svif.slave_drv.arvalid==1 && svif.slave_drv.arlock==1)begin
	      exclusive_acess[svif.slave_drv.arid]=svif.slave_drv.araddr;   //exc[5]=10
	         temp_addr = svif.slave_drv.araddr;

	      if(svif.slave_drv.arid >=0 && svif.slave_drv.arid<=30)
		       rd_master1=1;//master1 enable
	      if(svif.slave_drv.arid >=31 && svif.slave_drv.arid<=70)
		        rd_master2=1;//master1 enable
	      if(svif.slave_drv.arid >=71 && svif.slave_drv.arid<=128)
		        rd_master3=1;//master1 enable
               end

//exclusive write  //we are comaprring read address and write same also
//comaring read id and write id same, if diffrent exclusive failed, if same
	////awid=5  awaddr=20
	//exclusive pass 	       
       if(svif.slave_drv.awvalid==1 && svif.slave_drv.awlock==1)begin
	      if(svif.slave_drv.arid >=0 && svif.slave_drv.arid<=30)
		        wr_master1=1;//master1 enable
	      if(svif.slave_drv.arid >=31 && svif.slave_drv.arid<=70)
		        wr_master2=1;//master1 enable
	      if(svif.slave_drv.arid >=71 && svif.slave_drv.arid<=128)
		        wr_master3=1;//master1 enable

                  $display("slave rd_matser=%d  wr_master=%d",rd_master1,wr_master1);
		if(rd_master1==1 && wr_master1==1 || rd_master2==1 && wr_master2==1 || rd_master3==1 && wr_master3==1)begin //rd and wr in same master 
	       if(exclusive_acess[svif.slave_drv.awid]==svif.slave_drv.awaddr && exclusive_failed==0)begin  // ex[5]==20
		       $display("Exclusive succesful");
		       //mem_en=1;
		       temp_bresp<=2'b01;//Excluive ok response 
		       wr_master1=0;
		       rd_master1=0;
	       end
	       else begin 
		       $display("Exclusive fail");
		         mem_en=0;//disable;
		         temp_bresp<=2'b00;//ok response 
		       wr_master1=0;
		       rd_master1=0;
		       exclusive_failed=0;
		 end
	       end
		 else begin //write in diffret master 
			 //same address error 
			 //
			$display("slave side temp_Addr=%h  awaddr=%h",temp_addr, svif.slave_drv.awaddr);
	       if(temp_addr==svif.slave_drv.awaddr)begin  // ex[5]==20
		       exclusive_failed=1;	       
		end
	       end

       end
       else begin //normal or locked transaction 
               if(temp_addr==svif.slave_drv.awaddr)begin  // ex[5]==20
		       exclusive_failed=1;	       
		end
	end


			

//---------------------------------------------------------------------------------	      


       join 
	end//areset=1
    end
  endtask

   task read_fixed_data();
     count=0;
     for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
	svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_ptr + count]; 
	count=count+1;	
	end 
	svif.slave_drv.rid<=temp_read_id;//
        svif.slave_drv.rresp<=2'b00;//ok response 
   endtask

   task  read_incr_data();
		           //convert unaligned address to aligned address 
	rd_tx[temp_read_id].araddr= rd_tx[temp_read_id].araddr - (rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize)); 		   
        count=0;
				 for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
					
				svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_tx[temp_read_id].araddr + count]; 
								count=count+1;	
				end 
				svif.slave_drv.rid<=temp_read_id;//
				svif.slave_drv.rresp<=2'b00;//ok response 
	   
   endtask	   


	
endclass




//DDR SLAVE DRIVER 


//which all signals from slave those signals only we will allocate values
//inside slave driver, master signals we can allocate values 
class ddr_slave_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(ddr_slave_driver)
	function new(string name="", uvm_component parent); 
		super.new(name,parent);
	endfunction 
	//getting pointed virtual interface from top module 
	virtual ddr_interface.slave_mod svif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	if(!uvm_config_db#(virtual ddr_interface)::get(this,"","ddrvif",svif))
		`uvm_fatal(get_full_name,"FATAL  ERROR SLAVE DRIVER");	
	endfunction

  axi_tx wr_tx[int];//wr_tx[5]  wr_tx[10]
  axi_tx rd_tx[int];

  int count;
  bit [7:0] byte_count; //mainly used to temp_size/8
  reg [3:0] response_id;//mainly used copy write data id to response id
  bit [3:0] temp_read_id;//mainly used to store read first id 
  int temp_size;//mainly used to store total size of wdata 

  int k;
  bit [31:0] wrap_boundry_addr;
  bit [31:0] upper_boundry_addr;
  int read_k;
  bit [31:0] read_wrap_boundry_addr;
  bit [31:0] read_upper_boundry_addr;
  bit [1:0] temp_bresp;


  int wr_ptr=0;
  int rd_ptr=0;
  //create memeory 
  reg [7:0] mem [10000];//mem[0]  mem[1]  mem[2]

  //each byte of data  have diffrent address
  

//ACTUAL AXI opertion
	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever begin 
			@(svif.slave_drv);//t1, t2,t3,t8
			//we will check every postive edge of the clock reset
			//signals if reset=0  all outputs moving to unknown
		        //state or  if  1 w.r.t inputs output will work 
				if(svif.slave_drv.aresetn==0)begin  //SLAVE DRIVER IS NOT WORKING STATE 
					svif.slave_drv.awready<=1'bx;
					svif.slave_drv.wready<=1'bx;
					svif.slave_drv.bresp<=2'bxx;
					svif.slave_drv.bid<=4'bxxxx;
					svif.slave_drv.bvalid<=1'bx;
					svif.slave_drv.arready<=1'bx;
					svif.slave_drv.rdata<=0;
					svif.slave_drv.rvalid<=1'bx;
					svif.slave_drv.rlast<=1'bx;
					svif.slave_drv.rid<=4'bxxxx;
					svif.slave_drv.rresp<=2'bxx;
					for(int i=0; i<10000; i++)begin 
						mem[i]=0;
					end
		      //  foreach (svif.slave_drv.wdata[j])   if (j % 8 == 0) byte_count++;

				end

				else begin //svif.slave_drv.aresetn=1  SLAVE DRIVER WORKING STATE 

	//STEP1:				

					//when master not sending valid
					//request that time slave also not
					//ready to recive like that request 
				//1.write addressc channel
				if(svif.slave_drv.awvalid==0) //master is not sending valid address & control signals infomation
					svif.slave_drv.awready<=0;//slave also not ready to recive request
				//2.write data channel 
			        if(svif.slave_drv.wvalid==0)//master is not sending valid data 
					svif.slave_drv.wready<=0; //slave also not ready to recive data 

				//3.write response channel
				if(svif.slave_drv.bready==0) //master is not ready to recive response 
					svif.slave_drv.bvalid<=0;//slave also not send response 
				//4.read address channel
				if(svif.slave_drv.arvalid==0)//master is not sending valid read address & control signals information 
					svif.slave_drv.arready<=0;//slave also not ready to recive read address & control information from master 
				//5.read data channel
				if(svif.slave_drv.rready==0)//master is not ready to recive data and response 
					svif.slave_drv.rvalid<=0;//slave also not send data and response to master 
				//when master is ready to recive then only
				//slave will send otherwise slave connected
				//someother master (which master is ready)
	
    //STEP2: Master sending valid infomation or master ready recive
    //information from slave
    


 //awaddr=0  awid=5  awlen=3  awsize=2 awburst=1 awcache=0 awprot=0 awlock=0
 //awvlaid=1    -first clock cycle 
 //
 //awaddr=22   awid=10   awlen=3  awsize=2   awburst=1  awprot=0   awlock=0
 //awcache=0  awvalid=1  -- 2nd clock cycle 
 fork

       //1.write address channel
       if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx  wr_tx[5]=new();  wr_tx[10]=new()
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[5].awaddr=5  wr_tx[10].awaddr=20
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[5].awlen=3      wr_tx[10].awlen=0
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[5].awsize=2   wr_tx[10].awsize=2
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[5].awcacahe=0  wr_tx[10].awcacahe=0
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[5].awprot=0      wr_tx[10].awprot=0
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[5].awlock=0      wr_tx[10].awlock=0
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[5].awburst=1  wr_tx[10].awburst=1
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[5].awid=5          wr_tx[10].awid=10
	       
       end



 
 

  //master sending first beat data at 2nd clock and second beat data at 3rd
  //clockc awlen=1
       //2.write data channel
       if(svif.slave_drv.wvalid==1)begin //master sending valid data //2nd clock cyle 
	       svif.slave_drv.wready<=1;//slave also ready to recive request
			temp_size=$size(svif.slave_drv.wdata);

			//wdata=64 bit  awsize=2 32 bits   wstrb 8bit
			//= 00001111

			byte_count=temp_size/8 ;
//0- FIXED TRANSACTION 
//1- INCRIMENT TRANSACTION 
//2- WRAP TRANSACTION 


                 @( svif.slave_drv);// temp solution 
//----------------------------------------------------------------------
        //FIXED TRANSACTION 

 if(wr_tx[svif.slave_drv.wid].awburst==0)begin     
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t3, t4, t5, t6th  
  $display("FIXED WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin
				       //FIXED TRANSACTION not depends on
				       //wstrb	
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr +(2** wr_tx[svif.slave_drv.wid].awsize) ;        
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				     

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
		             end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
					      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				    
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
              
           end//awburst


//-----------------------------------------------------------------------	      
	   //INCRIMENT TRANSACTIOn   2.5 k lines 2.5k lines    2.5k lines 7.5k
	   //15k
	   if(wr_tx[svif.slave_drv.wid].awburst==1)begin     
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @( svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("INCRIMENT WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h time=%d", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb, $time);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
			
                              
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
 
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
				//	$display("insideslave driver  write awadr=%h, wdata=%h",wr_tx[svif.slave_drv.wid].awaddr,svif.slave_drv.wdata[i*8 +: 8]); 
									count=count+1;	//1,2,3,4
					end 
				end 
				



                       // $display("byte_cnt=%d",byte_count);
		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
       

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
				//	$display("inside write awadr=%h, wdata=%h",wr_tx[svif.slave_drv.wid].awaddr,svif.slave_drv.wdata[i*8 +: 8]); 
					count=count+1;	
					end 
				end 
			
		  wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	
                       				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
        
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
              
           end//awburst



//----------------------------------------------------------------------------------------------------


   //WRAP TRASNACTION 
   
	   if(wr_tx[svif.slave_drv.wid].awburst==2)begin 

              //step1 : if address is aligned then only enter inside
		  if(wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(wr_tx[svif.slave_drv.wid].awlen== 1 || wr_tx[svif.slave_drv.wid].awlen== 3 || wr_tx[svif.slave_drv.wid].awlen== 7 || wr_tx[svif.slave_drv.wid].awlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        k= (wr_tx[svif.slave_drv.wid].awaddr) / ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

		wrap_boundry_addr = k * ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         upper_boundry_addr= wrap_boundry_addr + ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;




	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("WRAP WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
                         //wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (temp_variable/8);
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);

			//when start is equals to upper_boundry address, start
			//address wrap add4ess  
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 0+4 =4   8  12  , 24	 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
		 //
            end//awlen
	    else //if number beats otherthan 2,4,8 & 16 
		    temp_bresp<=2'b10;//slave error 
	 end//aligned address check 
	    else //wrap with unaligned address 
		    temp_bresp<=2'b10;//slave error 


	    if(temp_bresp==2'b10)begin 
		    if(svif.slave_drv.wlast==1)begin
                svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b10;//slave error response 
	       svif.slave_drv.bid<=svif.slave_drv.wid;
       end
end       
              
           end//awburst

	end  //wvalid //

      			
 
            

//READ OPERTION 

       //4.read address channel   //st
       if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[5]=2    rd_tx[10]= 20
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
       end

  //   araddr=2  arsize=2  arlen=3   arburst
  //
  //
        //5.read data channel				
       if(svif.slave_drv.rready==1)begin //master is ready to recive read data or response    //st2
	       svif.slave_drv.rvalid<=1;//slave also ready to send rdata and response 

	       if(rd_tx.size()>0)begin //if some read address is avilable then only need to send read data 
		       rd_tx.first(temp_read_id);
//-----------------------------------------

            //FIXED TRANSACTIOn 		       
                if(rd_tx[temp_read_id].arburst==0)begin  //rd_tx[5].arburst
	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin  
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		  end

		       1:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		         end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active    
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
                         end 
		       3:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       6:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       7:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
    
  $display(" FIXED  READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_ptr = rd_ptr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
              end //burst


//---------------------------------------------------------------------------------------
	       //INCRIMENT TRANSACTION 
	       if(rd_tx[temp_read_id].arburst==1)begin  //rd_tx[5].arburst
	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       1:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;

		         end 
		       3:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end
	       endcase 
    
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
              end //burst




    //WRAP READ TRANSACTION  
	       if(rd_tx[temp_read_id].arburst==2)begin  //rd_tx[5].arburst
             //step1
	     //step2
	     //step3
	     //step4
	     //step1 : if address is aligned then only enter inside
		  if(rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(rd_tx[temp_read_id].arlen== 1 || rd_tx[temp_read_id].arlen== 3 || rd_tx[temp_read_id].arlen== 7 || rd_tx[temp_read_id].arlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        read_k= (rd_tx[temp_read_id].araddr) / ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

		read_wrap_boundry_addr = read_k * ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         read_upper_boundry_addr= read_wrap_boundry_addr + ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

  

	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin 
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       1:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();    
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       3:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8
                        //any beat start address is equals to upper boundry
			//address, start address move to wrap boundry addr
			if(rd_tx[temp_read_id].araddr == read_upper_boundry_addr)
				 rd_tx[temp_read_id].araddr= read_wrap_boundry_addr;

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
       end//2,4,8 & 16 beats of data 
       else 
	         svif.slave_drv.rresp<=2'b10;//slave error 
       end//aligned address
       else 
	       svif.slave_drv.rresp<=2'b10;//slave error 
              svif.slave_drv.rid<=temp_read_id;
              end //burst







	      rd_tx.delete(temp_read_id);//delete id 5 information from array 
      end//rd_tx size end 


       end//rready 


       join 
	end//areset=1
    end
  endtask

   task read_fixed_data();
     count=0;
     for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
	svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_ptr + count]; 
	count=count+1;	
	end 
	svif.slave_drv.rid<=temp_read_id;//
        svif.slave_drv.rresp<=2'b00;//ok response 
   endtask

   task  read_incr_data();
		           //convert unaligned address to aligned address 
	rd_tx[temp_read_id].araddr= rd_tx[temp_read_id].araddr - (rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize)); 	
        count=0;
				 for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
					
				svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_tx[temp_read_id].araddr + count];

			  //  $display("slave driver addr=%h  data=%h",rd_tx[temp_read_id].araddr,svif.slave_drv.rdata[i*8 +: 8] );	
								count=count+1;	
				end 
				svif.slave_drv.rid<=temp_read_id;//
				svif.slave_drv.rresp<=2'b00;//ok response 
	   
   endtask	   


	
endclass






//SRAM SLAVE DRIVER 


//which all signals from slave those signals only we will allocate values
//inside slave driver, master signals we can allocate values 
class sram_slave_driver extends uvm_driver#(axi_tx);
	`uvm_component_utils(sram_slave_driver)
	function new(string name="", uvm_component parent); 
		super.new(name,parent);
	endfunction 
	//getting pointed virtual interface from top module 
	virtual sram_interface.slave_mod svif;
	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
	if(!uvm_config_db#(virtual sram_interface)::get(this,"","sramvif",svif))
		`uvm_fatal(get_full_name,"FATAL  ERROR SLAVE DRIVER");	
	endfunction

  axi_tx wr_tx[int];//wr_tx[5]  wr_tx[10]
  axi_tx rd_tx[int];

  int count;
  bit [7:0] byte_count; //mainly used to temp_size/8
  reg [3:0] response_id;//mainly used copy write data id to response id
  bit [3:0] temp_read_id;//mainly used to store read first id 
  int temp_size;//mainly used to store total size of wdata 

  int k;
  bit [31:0] wrap_boundry_addr;
  bit [31:0] upper_boundry_addr;
  int read_k;
  bit [31:0] read_wrap_boundry_addr;
  bit [31:0] read_upper_boundry_addr;
  bit [1:0] temp_bresp;


  int wr_ptr=0;
  int rd_ptr=0;
  //create memeory 
  reg [7:0] mem [10000];//mem[0]  mem[1]  mem[2]

  //each byte of data  have diffrent address
  

//ACTUAL AXI opertion
	task run_phase(uvm_phase phase);
		super.run_phase(phase);
		forever begin 
			@(svif.slave_drv);//t1, t2,t3,t8
			//we will check every postive edge of the clock reset
			//signals if reset=0  all outputs moving to unknown
		        //state or  if  1 w.r.t inputs output will work 
				if(svif.slave_drv.aresetn==0)begin  //SLAVE DRIVER IS NOT WORKING STATE 
					svif.slave_drv.awready<=1'bx;
					svif.slave_drv.wready<=1'bx;
					svif.slave_drv.bresp<=2'bxx;
					svif.slave_drv.bid<=4'bxxxx;
					svif.slave_drv.bvalid<=1'bx;
					svif.slave_drv.arready<=1'bx;
					svif.slave_drv.rdata<=0;
					svif.slave_drv.rvalid<=1'bx;
					svif.slave_drv.rlast<=1'bx;
					svif.slave_drv.rid<=4'bxxxx;
					svif.slave_drv.rresp<=2'bxx;
					for(int i=0; i<10000; i++)begin 
						mem[i]=0;
					end
		      //  foreach (svif.slave_drv.wdata[j])   if (j % 8 == 0) byte_count++;

				end

				else begin //svif.slave_drv.aresetn=1  SLAVE DRIVER WORKING STATE 

	//STEP1:				

					//when master not sending valid
					//request that time slave also not
					//ready to recive like that request 
				//1.write addressc channel
				if(svif.slave_drv.awvalid==0) //master is not sending valid address & control signals infomation
					svif.slave_drv.awready<=0;//slave also not ready to recive request
				//2.write data channel 
			        if(svif.slave_drv.wvalid==0)//master is not sending valid data 
					svif.slave_drv.wready<=0; //slave also not ready to recive data 

				//3.write response channel
				if(svif.slave_drv.bready==0) //master is not ready to recive response 
					svif.slave_drv.bvalid<=0;//slave also not send response 
				//4.read address channel
				if(svif.slave_drv.arvalid==0)//master is not sending valid read address & control signals information 
					svif.slave_drv.arready<=0;//slave also not ready to recive read address & control information from master 
				//5.read data channel
				if(svif.slave_drv.rready==0)//master is not ready to recive data and response 
					svif.slave_drv.rvalid<=0;//slave also not send data and response to master 
				//when master is ready to recive then only
				//slave will send otherwise slave connected
				//someother master (which master is ready)
	
    //STEP2: Master sending valid infomation or master ready recive
    //information from slave
    


 //awaddr=0  awid=5  awlen=3  awsize=2 awburst=1 awcache=0 awprot=0 awlock=0
 //awvlaid=1    -first clock cycle 
 //
 //awaddr=22   awid=10   awlen=3  awsize=2   awburst=1  awprot=0   awlock=0
 //awcache=0  awvalid=1  -- 2nd clock cycle 
 fork

       //1.write address channel
       if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx  wr_tx[5]=new();  wr_tx[10]=new()
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[5].awaddr=5  wr_tx[10].awaddr=20
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[5].awlen=3      wr_tx[10].awlen=0
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[5].awsize=2   wr_tx[10].awsize=2
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[5].awcacahe=0  wr_tx[10].awcacahe=0
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[5].awprot=0      wr_tx[10].awprot=0
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[5].awlock=0      wr_tx[10].awlock=0
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[5].awburst=1  wr_tx[10].awburst=1
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[5].awid=5          wr_tx[10].awid=10
	       
       end



 
 

  //master sending first beat data at 2nd clock and second beat data at 3rd
  //clockc awlen=1
       //2.write data channel
       if(svif.slave_drv.wvalid==1)begin //master sending valid data //2nd clock cyle 
	       svif.slave_drv.wready<=1;//slave also ready to recive request
			temp_size=$size(svif.slave_drv.wdata);

			//wdata=64 bit  awsize=2 32 bits   wstrb 8bit
			//= 00001111

			byte_count=temp_size/8 ;
//0- FIXED TRANSACTION 
//1- INCRIMENT TRANSACTION 
//2- WRAP TRANSACTION 


                 @( svif.slave_drv);// temp solution 
//----------------------------------------------------------------------
        //FIXED TRANSACTION 

 if(wr_tx[svif.slave_drv.wid].awburst==0)begin     
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t3, t4, t5, t6th  
  $display("FIXED WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin
				       //FIXED TRANSACTION not depends on
				       //wstrb	
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr +(2** wr_tx[svif.slave_drv.wid].awsize) ;        
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				     

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
		             end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
					      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
								    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					mem[wr_ptr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
				end 
                     	wr_ptr = wr_ptr + (2** wr_tx[svif.slave_drv.wid].awsize);        
				    
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
              
           end//awburst


//-----------------------------------------------------------------------	      
	   //INCRIMENT TRANSACTIOn   2.5 k lines 2.5k lines    2.5k lines 7.5k
	   //15k
	   if(wr_tx[svif.slave_drv.wid].awburst==1)begin     
	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @( svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("INCRIMENT WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h time=%d", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb, $time);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
			
                              
			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
 
			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



                       // $display("byte_cnt=%d",byte_count);
		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
       

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
      

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
		  wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
	
                       				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                          wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0 //4
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 4 +4   =8
        
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
              
           end//awburst



//----------------------------------------------------------------------------------------------------


   //WRAP TRASNACTION 
   
	   if(wr_tx[svif.slave_drv.wid].awburst==2)begin 

              //step1 : if address is aligned then only enter inside
		  if(wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(wr_tx[svif.slave_drv.wid].awlen== 1 || wr_tx[svif.slave_drv.wid].awlen== 3 || wr_tx[svif.slave_drv.wid].awlen== 7 || wr_tx[svif.slave_drv.wid].awlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        k= (wr_tx[svif.slave_drv.wid].awaddr) / ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

		wrap_boundry_addr = k * ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         upper_boundry_addr= wrap_boundry_addr + ((2** wr_tx[svif.slave_drv.wid].awsize) * ( wr_tx[svif.slave_drv.wid].awlen +1)) ;




	       //slave need to know how many beats of data master is sending 
	      for(int i=0; i<=wr_tx[svif.slave_drv.wid].awlen; i++)begin  //wr_tx[5].awlen=3 

                 @(svif.slave_drv);//t4, t5, t6, t7th , t9th 
  $display("WRAP WRITE TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h wstrb=%h", i, wr_tx[svif.slave_drv.wid].awaddr, svif.slave_drv.wdata, svif.slave_drv.wstrb);		      
                			
			

			case(wr_tx[svif.slave_drv.wid].awsize)//wr_tx[5].awsize=2


				
				0:begin //1 byte is active in each beat 
                                count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
                         //wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (temp_variable/8);
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);

			//when start is equals to upper_boundry address, start
			//address wrap add4ess  
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 1:begin //2 bytes are active i each beat --byte_count diffrent lines 
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;


			         end
				 2:begin //4 bytes are active in each beat
                                     
				       count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0  i=1  i=2 i=3
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
									count=count+1;	//1,2,3,4
					end 
				end 
				



		       //step1: convert unaligned to aligned address
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));  //0
					 
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize); 
		        // 0+4 =4   8  12  , 24	 
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
	             
                     

				   
			          end
				  //svif.slave_drv.wdata[63:0]
				  //svif.slave_drv.wdata[127:0]
				  //svif.slave_drv.wdata[255:0]
				  3:begin //8 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end
				       //svif.slave_drv.wdata[i%8]  -- convert bit to
				       //bytes	
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  4:begin //16 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

			          end
				  5:begin //32 bytes are active in each beat
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
				
				/*wdata[31:0]  --- in the form bytes-4
				* wdata[63:0]   ---- 8    
				* wdaa[1023:0]    ---  byte_countbytes  */ 
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				   end
				  6:begin //64 bytes 
				   count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;

				    end
				  7:begin //byte_count bytes are active
				  count=0;
				for(int i=0; i<byte_count; i++)begin 
					if(svif.slave_drv.wstrb[i]==1)begin //i=0   i=1 i=2
					mem[wr_tx[svif.slave_drv.wid].awaddr + count] = svif.slave_drv.wdata[i*8 +: 8];
					count=count+1;	
					end 
				end 
			
                         wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr - (wr_tx[svif.slave_drv.wid].awaddr % (2** wr_tx[svif.slave_drv.wid].awsize));
			 wr_tx[svif.slave_drv.wid].awaddr = wr_tx[svif.slave_drv.wid].awaddr + (2** wr_tx[svif.slave_drv.wid].awsize);        
			if(wr_tx[svif.slave_drv.wid].awaddr == upper_boundry_addr)
				wr_tx[svif.slave_drv.wid].awaddr = wrap_boundry_addr;
 
				     end  

			endcase
			//every beat will check wwlast high or not, at any
			//clock cycle wlast is high thn eill store wid to
			//response_id
	 if(svif.slave_drv.awvalid==1)begin //master sending valid address & control infromation 
	       svif.slave_drv.awready<=1;//slave also ready to recive reqest 
	      //slave need to recive all address & cintrol 
	       wr_tx[svif.slave_drv.awid]=new();//ceating memeroy of axi_tx
	       wr_tx[svif.slave_drv.awid].awaddr=svif.slave_drv.awaddr; //wr_tx[20].awaddr=40  
	       wr_tx[svif.slave_drv.awid].awlen=svif.slave_drv.awlen;//wr_tx[20].awlen=3      
	       wr_tx[svif.slave_drv.awid].awsize=svif.slave_drv.awsize;//wr_tx[20].awsize=2  
	       wr_tx[svif.slave_drv.awid].awcache=svif.slave_drv.awcache;//wr_tx[20].awcacahe=0 
	       wr_tx[svif.slave_drv.awid].awprot=svif.slave_drv.awprot;//wr_tx[20].awprot=0     
	       wr_tx[svif.slave_drv.awid].awlock=svif.slave_drv.awlock;//wr_tx[20].awlock=0    
	       wr_tx[svif.slave_drv.awid].awburst=svif.slave_drv.awburst;//wr_tx[20].awburst=1 
	       wr_tx[svif.slave_drv.awid].awid=svif.slave_drv.awid;//wr_tx[20].awid=20        
	       end
	
              if(svif.slave_drv.wlast==1)begin //last beat of data 
	        	response_id=svif.slave_drv.wid;
			 //3.write response channel
               if(svif.slave_drv.bready==1)begin //master is ready to recive response
	       svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b00;//ok response 
	       svif.slave_drv.bid<=response_id;
		end

		end

                
		      		     	       
         	end //for

		 //3.write response channel
		 //
            end//awlen
	    else //if number beats otherthan 2,4,8 & 16 
		    temp_bresp<=2'b10;//slave error 
	 end//aligned address check 
	    else //wrap with unaligned address 
		    temp_bresp<=2'b10;//slave error 


	    if(temp_bresp==2'b10)begin 
		    if(svif.slave_drv.wlast==1)begin
                svif.slave_drv.bvalid<=1;//slave also ready to send response 
	       //bid and bresp from slave 
	       svif.slave_drv.bresp<=2'b10;//slave error response 
	       svif.slave_drv.bid<=svif.slave_drv.wid;
       end
end       
              
           end//awburst

	end  //wvalid //

      			
 
            

//READ OPERTION 

       //4.read address channel   //st
       if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[5]=2    rd_tx[10]= 20
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
       end

  //   araddr=2  arsize=2  arlen=3   arburst
  //
  //
        //5.read data channel				
       if(svif.slave_drv.rready==1)begin //master is ready to recive read data or response    //st2
	       svif.slave_drv.rvalid<=1;//slave also ready to send rdata and response 

	       if(rd_tx.size()>0)begin //if some read address is avilable then only need to send read data 
		       rd_tx.first(temp_read_id);
//-----------------------------------------

            //FIXED TRANSACTIOn 		       
                if(rd_tx[temp_read_id].arburst==0)begin  //rd_tx[5].arburst
	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin  
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		  end

		       1:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		         end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active    
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
                         end 
		       3:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       6:begin 
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       7:begin
		          read_fixed_data();
	if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
    
  $display(" FIXED  READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_ptr = rd_ptr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
              end //burst


//---------------------------------------------------------------------------------------
	       //INCRIMENT TRANSACTION 
	       if(rd_tx[temp_read_id].arburst==1)begin  //rd_tx[5].arburst
	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       1:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;

		         end 
		       3:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin 
			       read_incr_data();
        if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end
	       endcase 
    
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
              end //burst




    //WRAP READ TRANSACTION  
	       if(rd_tx[temp_read_id].arburst==2)begin  //rd_tx[5].arburst
             //step1
	     //step2
	     //step3
	     //step4
	     //step1 : if address is aligned then only enter inside
		  if(rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize) ==0)begin 
              //step2 : if number beat equals to 2,4,8 & 16 then only ehnter
		      if(rd_tx[temp_read_id].arlen== 1 || rd_tx[temp_read_id].arlen== 3 || rd_tx[temp_read_id].arlen== 7 || rd_tx[temp_read_id].arlen== 15)begin  
              //step3 : wrap boundry calucltaion
	        read_k= (rd_tx[temp_read_id].araddr) / ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

		read_wrap_boundry_addr = read_k * ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

	      
              //step4 :  upper boundry calculation 

	         read_upper_boundry_addr= read_wrap_boundry_addr + ((2** rd_tx[temp_read_id].arsize) * ( rd_tx[temp_read_id].arlen +1)) ;

  

	       //how many beats of data need to send from memeory 
	       for(int i=0; i<=rd_tx[temp_read_id].arlen; i++)begin//4 times  
	       //what is the size of beat 
               case(rd_tx[temp_read_id].arsize)
		       0:begin 
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
	               end 
		       1:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
		       2:begin //rdata byte_count bytes awize=2 only 4 bytes are active 
			       read_incr_data();    
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       3:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       4:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       5:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       6:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end 
		       7:begin
			       read_incr_data();
				if(i == rd_tx[temp_read_id].arlen) svif.slave_drv.rlast<=1;
		       end
	       endcase 
  $display(" INCRIMENT   READ TRASNACTION beat number %d start_addr=%h curreant_beta_data=%h ", i, rd_tx[temp_read_id].araddr, svif.slave_drv.rdata);
				//next beat start address 
			rd_tx[temp_read_id].araddr = rd_tx[temp_read_id].araddr + (2** rd_tx[temp_read_id].arsize);	 // addr =0 +4=4   8
                        //any beat start address is equals to upper boundry
			//address, start address move to wrap boundry addr
			if(rd_tx[temp_read_id].araddr == read_upper_boundry_addr)
				 rd_tx[temp_read_id].araddr= read_wrap_boundry_addr;

			@(svif.slave_drv);//between one beat to anothe beat making one clock cycle dealy
		          svif.slave_drv.rlast<=0;	
                           //need to check every posedge of clock arvalid is
			   //high or not 
	      if(svif.slave_drv.arvalid==1)begin //master sending valid read address & co ntrol information 
	       svif.slave_drv.arready<=1;//slave also ready to recive read request
	       rd_tx[svif.slave_drv.arid]=new();//rd_tx[20] size is 3 
	       rd_tx[svif.slave_drv.arid].araddr=svif.slave_drv.araddr; 
	       rd_tx[svif.slave_drv.arid].arlen=svif.slave_drv.arlen;
	       rd_tx[svif.slave_drv.arid].arsize=svif.slave_drv.arsize;
	       rd_tx[svif.slave_drv.arid].arcache=svif.slave_drv.arcache;
	       rd_tx[svif.slave_drv.arid].arprot=svif.slave_drv.arprot;
	       rd_tx[svif.slave_drv.arid].arlock=svif.slave_drv.arlock;
	       rd_tx[svif.slave_drv.arid].arburst=svif.slave_drv.arburst;
	       rd_tx[svif.slave_drv.arid].arid=svif.slave_drv.arid;
               end//if
      

	       end//for loop
       end//2,4,8 & 16 beats of data 
       else 
	         svif.slave_drv.rresp<=2'b10;//slave error 
       end//aligned address
       else 
	       svif.slave_drv.rresp<=2'b10;//slave error 
              svif.slave_drv.rid<=temp_read_id;
              end //burst







	      rd_tx.delete(temp_read_id);//delete id 5 information from array 
      end//rd_tx size end 


       end//rready 


       join 
	end//areset=1
    end
  endtask

   task read_fixed_data();
     count=0;
     for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
	svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_ptr + count]; 
	count=count+1;	
	end 
	svif.slave_drv.rid<=temp_read_id;//
        svif.slave_drv.rresp<=2'b00;//ok response 
   endtask

   task  read_incr_data();
		           //convert unaligned address to aligned address 
	rd_tx[temp_read_id].araddr= rd_tx[temp_read_id].araddr - (rd_tx[temp_read_id].araddr % (2** rd_tx[temp_read_id].arsize)); 		   
        count=0;
				 for(int i=0; i<(2** rd_tx[temp_read_id].arsize) ; i++)begin //4times 
					
				svif.slave_drv.rdata[i*8 +: 8] <= mem[rd_tx[temp_read_id].araddr + count]; 
								count=count+1;	
				end 
				svif.slave_drv.rid<=temp_read_id;//
				svif.slave_drv.rresp<=2'b00;//ok response 
	   
   endtask	   
	
endclass






