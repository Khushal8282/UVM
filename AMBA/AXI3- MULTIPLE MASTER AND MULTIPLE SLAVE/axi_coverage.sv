class usb_coverage extends uvm_subscriber#(axi_tx);
	`uvm_component_utils(usb_coverage)
	axi_tx tx;

//covergroups, coverpoints,bins and cross coverage -- coverage models 
covergroup  axi_cg;
	AWBURST:coverpoint tx.awburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	AWSIZE:coverpoint tx.awsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		 	 }
	 AWLEN:coverpoint tx.awlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       AWLOCK :  coverpoint tx.awlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     AWPROT: coverpoint tx.awprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   AWCACHE: coverpoint tx.awcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    BRESP:coverpoint tx.bresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }

//read opertion 	   

            	ARBURST:coverpoint tx.arburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	ARSIZE:coverpoint tx.arsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		
	 }
	 ARLEN:coverpoint tx.arlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       ARLOCK :  coverpoint tx.arlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     ARPROT: coverpoint tx.arprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   ARCACHE: coverpoint tx.arcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREEE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    RRESP:coverpoint tx.rresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }
	    
 //cross coverage for checking all combination awburst, len and size 
   ALL_COMBINATION_WRITE:cross AWLEN,AWBURST,AWSIZE;//16x3x8 =336  bins created
   ALL_COMBINATION_READ: cross ARLEN, ARBURST,ARSIZE;

endgroup 

	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
		axi_cg=new();
	endfunction 


	//no need of tlm object creation
	function void write(axi_tx t);
		tx=t;
		axi_cg.sample();
	endfunction 	
endclass



//PCIE_COVERAGE
class pcie_coverage extends uvm_subscriber#(axi_tx);
	`uvm_component_utils(pcie_coverage)
	axi_tx tx;

//covergroups, coverpoints,bins and cross coverage -- coverage models 
covergroup  axi_cg;
	AWBURST:coverpoint tx.awburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	AWSIZE:coverpoint tx.awsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		 bins THITEE_TWO_BYTES = {5};
		 bins SIXTEE_FOUR_BYTES = {6};
		 bins ONE_TWENTEE_BYTES = {7};
	 }
	 AWLEN:coverpoint tx.awlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       AWLOCK :  coverpoint tx.awlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     AWPROT: coverpoint tx.awprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   AWCACHE: coverpoint tx.awcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    BRESP:coverpoint tx.bresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }

//read opertion 	   

            	ARBURST:coverpoint tx.arburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	ARSIZE:coverpoint tx.arsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		 bins THITEE_TWO_BYTES = {5};
		 bins SIXTEE_FOUR_BYTES = {6};
		 bins ONE_TWENTEE_BYTES = {7};
	 }
	 ARLEN:coverpoint tx.arlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       ARLOCK :  coverpoint tx.arlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     ARPROT: coverpoint tx.arprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   ARCACHE: coverpoint tx.arcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREEE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    RRESP:coverpoint tx.rresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }
	    
 //cross coverage for checking all combination awburst, len and size 
   ALL_COMBINATION_WRITE:cross AWLEN,AWBURST,AWSIZE;//16x3x8 =336  bins created
   ALL_COMBINATION_READ: cross ARLEN, ARBURST,ARSIZE;

endgroup 

	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
		axi_cg=new();
	endfunction 


	//no need of tlm object creation
	function void write(axi_tx t);
		tx=t;
		axi_cg.sample();
	endfunction 	
endclass



//proc_coverage 
class proc_coverage extends uvm_subscriber#(axi_tx);
	`uvm_component_utils(proc_coverage)
	axi_tx tx;

//covergroups, coverpoints,bins and cross coverage -- coverage models 
covergroup  axi_cg;
	AWBURST:coverpoint tx.awburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	AWSIZE:coverpoint tx.awsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		 bins THITEE_TWO_BYTES = {5};
		 bins SIXTEE_FOUR_BYTES = {6};
		 bins ONE_TWENTEE_BYTES = {7};
	 }
	 AWLEN:coverpoint tx.awlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       AWLOCK :  coverpoint tx.awlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     AWPROT: coverpoint tx.awprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   AWCACHE: coverpoint tx.awcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    BRESP:coverpoint tx.bresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }

//read opertion 	   

            	ARBURST:coverpoint tx.arburst{
		bins FIXED_TRANSACTION={0};
	        bins INCRIMNT_TRANSACTION={1};
		bins WRAP_TRANSACTION ={2};
		ignore_bins RESERVED ={3};
	}
	ARSIZE:coverpoint tx.arsize {
		 bins BYTE = {0};
		 bins TWO_BYTES = {1};
		 bins  FOUR_BYTES = {2};
		 bins EIGHT_BYTES = {3};
		 bins SIXTEEN_BYTES = {4};
		 bins THITEE_TWO_BYTES = {5};
		 bins SIXTEE_FOUR_BYTES = {6};
		 bins ONE_TWENTEE_BYTES = {7};
	 }
	 ARLEN:coverpoint tx.arlen{
		 bins  ONE_BEAT={0};
		 bins  TWO_BEAT={1};
		 bins  THREE_BEAT={2};
		 bins  FOUR_BEAT={3};
		 bins  FIVE_BEAT={4};
		 bins  SIX_BEAT={5};
		 bins  SEVEN_BEAT={6};
		 bins  EIGHT_BEAT={7};
		 bins  NINE_BEAT={8};
		 bins  TEN_BEAT={9};
		 bins  ELEVEN_BEAT={10};
		 bins  TEWEL_BEAT={11};
		 bins  TIRTEEN_BEAT={12};
		 bins  FOURTEEN_BEAT={13};
		 bins  FIFTEEN_BEAT={14};
		 bins  SIXTEEN_BEAT={15};
	 }

       ARLOCK :  coverpoint tx.arlock{
                   bins OK_TRANSFER={0};
                   bins EXCLUSIVE_OK_TRANSFER={1};
	           bins LOCKED_TRANSFER={2};
	        }


     ARPROT: coverpoint tx.arprot{
                    bins NORMAL_SECURE_DATA={0};
                    bins PRIVILAGED_SECURE_DATA={1};
                    bins NORMAL_NONSECURE_DATA={2};
	            bins PRIVILAGED_NONSECURE_DATA={3};
		    bins NORMAL_SECURE_INSTRUCTION={4};
		    bins PRIVALAGED_SECURE_INSTRUCTION={5};
		    bins NORMAL_NONSECURE_INSTRUCION={6};
		    bins PRIVILAGED_NON_SCURE_INSTRUCTION={7};
	    }

   ARCACHE: coverpoint tx.arcache{
                  bins NON_CHACBLE_NON_BUFFRABLE ={0};
                  bins BUFFRABLE_ONLY ={1};
	          bins CACHEBLE_NOT_ALLOCATE={2};
	          bins CACHBLE_BUFFRABLE_NOT_ALLOCATE={3};
	          ignore_bins RESEVED_ONE ={4};
	          ignore_bins RESERVED_TWO={5};
	          bins CACHBLE_WRITE_TROGH_READ_ONLY={6};
	          bins CACHBLE_WRITE_BACK_READ_ONLY={7};
	          ignore_bins RESEVED_THREEE ={8};
	          ignore_bins RESERVED_FOUR={9};
	          bins CACHBLE_WRITE_TROGH_WRITE_ONLY={10};
	          bins CACHBLE_WRITE_BACK_WRIT_ONLY={11};
	          ignore_bins RESEVED_FIVE ={12};
	          ignore_bins RESERVED_SIX={13};
	          bins CACHBLE_WRITE_TROGH_WRITE_READ={14};
	          bins CACHBLE_WRITE_BACK_WRIT_READ={15};
	  }

    //WSTRB --SCOREBORD WILL TAKE CARE

    RRESP:coverpoint tx.rresp{
	         bins OK_RESPONSE={0};
                 bins EX_OK_RESPONSE={1};
	         bins SLAVE_ERROR={2};
	         bins DECODE_ERROR={3};
	   }
	    
 //cross coverage for checking all combination awburst, len and size 
   ALL_COMBINATION_WRITE:cross AWLEN,AWBURST,AWSIZE;//16x3x8 =336  bins created
   ALL_COMBINATION_READ: cross ARLEN, ARBURST,ARSIZE;

endgroup 

	function new(string name="", uvm_component parent=null);
		super.new(name,parent);
		axi_cg=new();
	endfunction 


	//no need of tlm object creation
	function void write(axi_tx t);
		tx=t;
		axi_cg.sample();
	endfunction 	
endclass
