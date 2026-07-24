
//basse sequece 
class axi_base_sequence extends uvm_sequence#(axi_tx);
	`uvm_object_utils(axi_base_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

endclass



//TESTCASE1: SINGLE WR_RD SEQUENCE INCR
class axi_single_wr_rd_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_single_wr_rd_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==1; req.awlen==4; req.awsize==1; req.awburst==1; req.awid==5;});
		//first read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==1; req.arlen==4; req.arsize==1; req.arburst==1; req.arid==5;});
	        endtask
endclass




//TESTCASE2:Multiple write & read transaction  INCR 
class axi_multiple_wr_rd_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==7; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==5;});
		//second write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==30; req.awlen==8; req.awsize==2; req.awburst==1; req.awid==10;});
		//3rd write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==100; req.awlen==15; req.awsize==2; req.awburst==1; req.awid==11;});
		//4th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==200; req.awlen==0; req.awsize==2; req.awburst==1; req.awid==12;});
		//5th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==300; req.awlen==1; req.awsize==2; req.awburst==1; req.awid==13;});
		//first read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==7; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==5;});
		//second  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==30; req.arlen==8; req.arsize==2; req.arburst==1; req.arid==10;});
		//3rd  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==100; req.arlen==15; req.arsize==2; req.arburst==1; req.arid==11;});
		//4th  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==200; req.arlen==0; req.arsize==2; req.arburst==1; req.arid==12;});
		//5th   read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==300; req.arlen==1; req.arsize==2; req.arburst==1; req.arid==13;});
        endtask
endclass


class axi_multiple_wr_rd_sequence_write_then_read extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_sequence_write_then_read )
	function new(string name="");
		super.new(name);
	endfunction 

	axi_tx wr_tx[$];

	task body();
	//	for(int i=0; i<=15; i++)begin 
	//	//first write then read
	//	`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr<5000; req.awlen==i; req.awsize==2; req.awburst==1; req.awid==i; req.araddr==req.awaddr; req.arlen==i; req.arsize==2; req.arburst==1; req.arid==i;});  
	//end	
		//second write then read 
	/*	`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==100; req.awlen==10; req.awsize==2; req.awburst==1; req.awid==11; req.araddr==100; req.arlen==10; req.arsize==2; req.arburst==1; req.arid==11;});
		//3rd write the read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==303; req.awlen==15; req.awsize==2; req.awburst==1; req.awid==12; req.araddr==303; req.arlen==15; req.arsize==2; req.arburst==1; req.arid==12;});*/
               
	       for(int i=0; i<=15; i++)begin 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==i*200; req.awlen==i; req.awsize==2; req.awburst==1;});
		wr_tx.push_back(req);
	       end 

	       for(int i=0; i<=15; i++)begin 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==wr_tx[i].awaddr; req.arlen==wr_tx[i].awlen; req.arsize==wr_tx[i].awsize; req.arburst==wr_tx[i].awburst;});
	       end 

	        endtask
endclass



class out_of_order_seq extends axi_base_sequence;
	`uvm_object_utils(out_of_order_seq)
	function new(string name="");
		super.new(name);
	endfunction 
	task body();
		//first write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==4; req.awid==5; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==0;})
		//second write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==100; req.awid==10; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==0;})
		//3rd write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==200; req.awid==12; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==0;})
                //first write data related to awid=12 or awaddr=200 becuse
		//wid=12    3rd  write address data moving first to slave
		//driver 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==12; req.wvalid==1; req.awvalid==0;})//data is random
                //2nd write data related to awid=5 or awaddr=4 becuse
		//wid=5, first write address data moving second time to slave
		//driver  
		 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==5; req.wvalid==1; req.awvalid==0;})//data is random
		
                //3rd write data related to awid=10 or awaddr=100 becuse
		//wid=10   , second write address data will send to slave
		//driver 3rd time.
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==10; req.wvalid==1; req.awvalid==0;})//data is random

		//read transaction 

		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==100; req.arid==7; req.arlen==3; req.arsize==2; req.arburst==1; }) //  100 th address write data  
		//second write address 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==200; req.arid==1; req.arlen==3; req.arsize==2; req.arburst==1; })//   200th address write data 
		//3rd write address 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==4; req.arid==2; req.arlen==3; req.arsize==2; req.arburst==1; })//5th address write data expecting
                //3 data we will genrate diffrent order w.r.t addresss 




	endtask
endclass


//overlaping transaction 
class overlaping_seq extends axi_base_sequence;
	`uvm_object_utils(overlaping_seq)
	function new(string name="");
		super.new(name);
	endfunction 
	task body();
		//first write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==4; req.awid==5; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==0;})
		//second write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==100; req.awid==10; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==0;})
		//3rd write address 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==200; req.awid==12; req.awlen==3; req.awsize==2; req.awburst==1; req.awvalid==1; req.wvalid==1; req.wid==5; })

                //first write data related also sending 4th write address  
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==12; req.wvalid==1; req.awvalid==1; req.awaddr==300; req.awid==15; req.awlen==3; req.awsize==2; req.awburst==1; })//data is random
                //2nd write data related to awid=5 or awaddr=4 becuse
		//wid=5, first write address data moving second time to slave
		//driver  
		 
	//	`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==5; req.wvalid==1; req.awvalid==0;})//data is random //awlen=0 
		
                //3rd write data related to awid=10 or awaddr=100 becuse
		//wid=10   , second write address data will send to slave
		//driver 3rd time.
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==10; req.wvalid==1; req.awvalid==0;})//data is random
//4th write data 
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.wid==15; req.wvalid==1; req.awvalid==0;})//data is random
		//read transaction 

		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==100; req.arid==7; req.arlen==3; req.arsize==2; req.arburst==1; }) //  100 th address write data  
		//second write address 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==200; req.arid==1; req.arlen==3; req.arsize==2; req.arburst==1; })//   200th address write data 
		//3rd write address 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==4; req.arid==2; req.arlen==3; req.arsize==2; req.arburst==1; })//5th address write data expecting
                //3 data we will genrate diffrent order w.r.t addresss 
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==300; req.arid==8; req.arlen==3; req.arsize==2; req.arburst==1; })//5th address write data expecting




	endtask
endclass



//1.multiple write and read wrap transaction 

class axi_multiple_wr_rd_wrap_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_wrap_sequence )
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write then read  awaddr=4  awlen=3  awsize=2 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==4; req.awlen==3; req.awsize==2; req.awburst==2; req.awid==5; req.araddr==4; req.arlen==3; req.arsize==2; req.arburst==2; req.arid==5;});       
		//second write then read  awaddr='h38 awlen=3 awsize=2
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr=='h38; req.awlen==3; req.awsize==2; req.awburst==2; req.awid==11; req.araddr=='h38; req.arlen==3; req.arsize==2; req.arburst==2; req.arid==11;});
	endtask
endclass




//2.wrap with unaligned address  - slave error response  
class axi_multiple_wr_rd_wrap_un_aligned_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_wrap_un_aligned_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write then read  awaddr=4  awlen=3  awsize=2 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==3; req.awlen==3; req.awsize==2; req.awburst==2; req.awid==5; req.araddr==3; req.arlen==3; req.arsize==2; req.arburst==2; req.arid==5;});       
		//second write then read  awaddr='h38 awlen=3 awsize=2
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr=='h39; req.awlen==3; req.awsize==2; req.awburst==2; req.awid==11; req.araddr=='h39; req.arlen==3; req.arsize==2; req.arburst==2; req.arid==11;});
	endtask
endclass



//3.wrap with otherthan 2,4,8 & 16 beats   -- slave error response 

class axi_multiple_wr_rd_wrap_other_than_2_4_8_16_beats_sequences extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_wrap_other_than_2_4_8_16_beats_sequences)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write then read  awaddr=4  awlen=3  awsize=2 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==4; req.awlen==5; req.awsize==2; req.awburst==2; req.awid==5; req.araddr==4; req.arlen==5; req.arsize==2; req.arburst==2; req.arid==5;});       
		//second write then read  awaddr='h38 awlen=3 awsize=2
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr=='h38; req.awlen==9; req.awsize==2; req.awburst==2; req.awid==11; req.araddr=='h38; req.arlen==9; req.arsize==2; req.arburst==2; req.arid==11;});
	endtask
endclass

//assigment 
//-------------
//overlpaing with wrap transaction 


//out_of_order transaction with wrap 



//--------------
//1.multiple write and read fixed transaction
 class axi_multiple_wr_rd_fixed_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_fixed_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
			//first write then read
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==7; req.awlen==4; req.awsize==2; req.awburst==0; req.awid==5; req.araddr==7; req.arlen==4; req.arsize==2; req.arburst==0; req.arid==5;});       
		//second write then read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==100; req.awlen==10; req.awsize==2; req.awburst==0; req.awid==11; req.araddr==100; req.arlen==10; req.arsize==2; req.arburst==0; req.arid==11;});
		//3rd write the read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==303; req.awlen==15; req.awsize==2; req.awburst==0; req.awid==12; req.araddr==303; req.arlen==15; req.arsize==2; req.arburst==0; req.arid==12;});


			        endtask
endclass

//2.multiple write and read without addres 
 class axi_multiple_wr_rd_fixed_without_addr_sequence extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_fixed_without_addr_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write then read
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==0; req.awid==5; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==0; req.arid==5;});       
		//second write then read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==10; req.awsize==2; req.awburst==0; req.awid==11; req.araddr==0; req.arlen==10; req.arsize==2; req.arburst==0; req.arid==11;});
		//3rd write the read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==15; req.awsize==2; req.awburst==0; req.awid==12; req.araddr==0; req.arlen==15; req.arsize==2; req.arburst==0; req.arid==12;});

		        endtask
endclass

//assigment 
//3. out of order 
//4. overlpaing transaction 

//same address back to back write and read 
//
//first 2 writes then 2 reads   -- overriding 
//same address back tp vcak fixed test
 class same_address_back_to_back_fixed_sequence extends axi_base_sequence;
	`uvm_object_utils(same_address_back_to_back_fixed_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==0; req.awid==5;});
		//second write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==8; req.awsize==2; req.awburst==0; req.awid==10;});
		//3rd write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==15; req.awsize==2; req.awburst==0; req.awid==11;});
		//4th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==0; req.awsize==2; req.awburst==0; req.awid==12;});
		//5th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==1; req.awsize==2; req.awburst==0; req.awid==13;});
		//first read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==0; req.arid==5;});
		//second  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==8; req.arsize==2; req.arburst==0; req.arid==10;});
		//3rd  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==15; req.arsize==2; req.arburst==0; req.arid==11;});
		//4th  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==0; req.arsize==2; req.arburst==0; req.arid==12;});
		//5th   read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==1; req.arsize==2; req.arburst==0; req.arid==13;});
	        endtask
endclass

//same address back to bcak inriment sequence

 class same_address_back_to_back_incr_sequence extends axi_base_sequence;
	`uvm_object_utils(same_address_back_to_back_incr_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==5;});
		//second write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==10;});
		//3rd write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==11;});
		//4th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==12;});
		//5th write
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==13;});
		//first read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==5;});
		//second  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==10;});
		//3rd  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==11;});
		//4th  read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==12;});
		//5th   read
		`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==13;});
	        endtask
endclass



//first write, first read then second write and second read 

 class same_address_wr_then_rd_incr_sequence extends axi_base_sequence;
	`uvm_object_utils(same_address_wr_then_rd_incr_sequence)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
			//first write then read
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==5; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==5;});       
		//second write then read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==11; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==11;});
		//3rd write the read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==0; req.awlen==4; req.awsize==2; req.awburst==1; req.awid==12; req.araddr==0; req.arlen==4; req.arsize==2; req.arburst==1; req.arid==12;});

		        endtask
endclass



//3 write transaction and 3 read transaction write than read 
//incr,wrap,fixed
class axi_multiple_wr_rd_incr_wrap_fix_seq extends axi_base_sequence;
	`uvm_object_utils(axi_multiple_wr_rd_incr_wrap_fix_seq)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		for(int i=0; i<16; i++)begin 
		//first write then read
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==100*i; req.awlen==i; req.awsize==2; req.awburst==1; req.awid==5; req.araddr==100*i; req.arlen==i; req.arsize==2; req.arburst==1; req.arid==5;});  
	end
	/*
		//second write then read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==100; req.awlen==3; req.awsize==2; req.awburst==2; req.awid==11; req.araddr==100; req.arlen==3; req.arsize==2; req.arburst==2; req.arid==11;});
		//3rd write the read 
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==1; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==1; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==2; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==2; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==5; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==5; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==6; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==6; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==7; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==7; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==8; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==8; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==9; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==9; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==10; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==10; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==11; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==11; req.arsize==2; req.arburst==0; req.arid==12;});
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;  req.awlen==12; req.awsize==2; req.awburst==0; req.awid==12; req.arlen==12; req.arsize==2; req.arburst==0; req.arid==12;});*/
	        endtask
endclass



class axi_wr_parallel_rd_seq extends axi_base_sequence;
	`uvm_object_utils(axi_wr_parallel_rd_seq)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();
		//first write then read
		`uvm_do_with(req,{req.rd==WRITE_ONLY; req.awaddr==7; req.awlen==3; req.awsize==2; req.awburst==1; req.awid==5;});       
		//second write then read 
		`uvm_do_with(req,{req.rd==WRITE_PARALLEL_READ; req.awaddr==100; req.awlen==3; req.awsize==2; req.awburst==1; req.awid==11; req.araddr==7; req.arlen==3; req.arsize==2; req.arburst==1; });

		//3rd write the read 
	//	`uvm_do_with(req,{req.rd==WRITE_PARALLEL_READ; req.awaddr==200; req.awlen==3; req.awsize==2; req.awburst==1; req.awid==13; req.araddr==100; req.arlen==3; req.arsize==2; req.arburst==1; });

	//	//4th read only
	//	`uvm_do_with(req,{req.rd==READ_ONLY; req.araddr==200; req.arlen==3; req.arsize==2; req.arburst==1;});

	        endtask
endclass



class axi_coverage_seq extends axi_base_sequence;
	`uvm_object_utils(axi_coverage_seq)
	function new(string name="");
		super.new(name);
	endfunction 

	task body();

		for(int i=0; i<100; i++)begin 
		//first write then read
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==(200*i); req.awburst==1; req.araddr==req.awaddr; req.arlen==req.awlen; req.arsize==req.awsize; req.arburst==1;});    
	end	
		//second write then read
		for(int i=0; i<50; i++)begin  
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==(100*i); req.awburst==2; req.awlen inside{1,3,7,15};req.araddr==req.awaddr; req.arlen==req.awlen; req.arsize==req.awsize; req.arburst==2;});
	end
		//3rd write the read 
		for(int i=0; i<100; i++)begin
		`uvm_do_with(req,{req.rd==WRITE_THEN_READ;   req.awburst==0;  req.arlen==req.awlen; req.arsize==req.awsize; req.arburst==0;});
	end
	//	`uvm_do_with(req,{req.rd==WRITE_THEN_READ; req.awaddr==100; req.awburst==2;req.araddr==req.awaddr; req.awlen==5; req.arlen==req.awlen; req.arsize==req.awsize; req.arburst==2;});
	  
	        endtask
endclass






//out_of_order with fixed   awdi=5,l,s   awid=10 l,s
//overlpaing with fixed 


//13 + 2+2 = 17 testcases 
//
//INCR
//WRAP
//FIXED
//Out_of_order
//Overlpaing 
//
//30+testcases 
//
//
//tescase   mix of all 3 transaction 
//3 write transaction  and read transaction 
//incr, wrap and fixed 
//all comibiation of awlen and awsize 
//narrow transfer
//cov, sco, mon, asseertion  




//next week 


//wrap 5 tes
//fixed 5 ttes
//slave err
//incr 2 test
//15+testcases 

//50 +sequences needed to verify all features of axi 
//
//prot & cacahe 15 testcases 
//wrap 5 test cases 
//fieex 4 test 
//5 test cases 
//4kb 2 test
//slave, decode, ex_ok, 
//loxked 3 testcases 
//awlen and awsize 

