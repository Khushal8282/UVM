class ahb_base_master_seqs1 extends uvm_sequence #(ahb_trans);

  //factory registration
    `uvm_object_utils(ahb_base_master_seqs1)


  //trans class hendle
     ahb_trans trans_h;


  //function overriding
     function new ( string name = "ahb_base_master_seqs1");
	      super.new(name);
     endfunction


    task body();
	    
	    begin
	            /*trans_h = new();
	 	      start_item(trans_h);
		      assert(trans_h.randomize());
		      finish_item(trans_h);*/
		//    `uvm_do_with (req,{ Haddr < 20; Hwdata < 14; });
	
	     `uvm_do_with (req, {start_addr == 144; burst_len == 8; burst_type_e == INCR ;no_of_bytes == 4 ;  })
		`uvm_do_with (req, {start_addr == 88; burst_len == 4; burst_type_e == INCR ;no_of_bytes == 8 ; rdwr_e == READ;  })
		    // `uvm_do_with (req, {start_addr == 88; H_size == 2; burst_len == 4; })
       	    end
		
    endtask


endclass
