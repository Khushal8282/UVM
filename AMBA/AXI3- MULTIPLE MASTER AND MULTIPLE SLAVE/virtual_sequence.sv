class top_sequence extends uvm_sequence#(axi_tx);
	`uvm_object_utils(top_sequence)
	function new(string name="");
		super.new(name);
	endfunction 
     //we need to include multiple sequence 
     //incr
     //wrap
     //fixed 
     axi_multiple_wr_rd_sequence_write_then_read  incr_seq;
     axi_multiple_wr_rd_wrap_sequence   wrap_seq;
     axi_multiple_wr_rd_fixed_sequence  fixed_seq;
     axi_locked_access_sequence    lock_seq;
     axi_simple_sequence  seq;
     axi_exclusive_write_sequence  wr_seq;
     axi_exclusive_read_sequence  rd_seq;
     axi_exclusive_read_another_sequence  another_rd_seq;
     axi_exclusive_write_another_sequence  another_wr_seq;
     axi_exclusive_write_another_sequence_wr  another_wr_seq_wr;
     axi_prot_sequence  prot_seq;
     out_of_order_seq  out_seq;
     overlaping_seq     over_seq;
     axi_4kb_sequence  seq_4kb;
     axi_coverage_seq   cov_seq;

     `uvm_declare_p_sequencer(top_sequencer);

     task body();
	     starting_phase.raise_objection(this);
	     /*master1 rd(exclusive)    --masterr_wr2(normal)    ---master1wr(excuslive)   

       5                          10                        5    -- exclusive is sucessfull  --master1 recived ex-ok respo
              begin	      
	     `uvm_do_on(rd_seq, p_sequencer.usbsqr); //read only  addr=0   usbmaster sending rd address=0(exclusive)
	     `uvm_do_on(another_wr_seq, p_sequencer.pciesqr); //pcie master sending wr address=100
	     `uvm_do_on(wr_seq, p_sequencer.usbsqr); //usb master sendin wr address =0(exclusive)
          end */

        /*--master1_rd(exclusive)     --master2_wr(normal)   --master1wr(exclusive)   --master2_rd(exclusive)     --master2_wr(exclusive)


    5                               5(ok,normal is sucessful)   5(exclusive failed ok)  10                  10(exclsuive succesful)


	*
		*
		* begin	      
	     `uvm_do_on(rd_seq, p_sequencer.usbsqr); //read only  addr=0   usbmaster sending rd address=0(exclusive)
	     `uvm_do_on(another_wr_seq, p_sequencer.pciesqr); //pcie master sending wr address=0
	     `uvm_do_on(wr_seq, p_sequencer.usbsqr); //usb master sendin wr address =0(exclusive)   faild 
	     `uvm_do_on(another_rd_seq, p_sequencer.pciesqr); //pcie master sending wr address=100(exclusive)
	     `uvm_do_on(another_wr_seq_wr, p_sequencer.pciesqr); //pcie master sending wr address=100 (sucesfull)
	     
          end */



	     begin 
	     `uvm_do_on(cov_seq, p_sequencer.usbsqr); //read only  addr=0   usbmaster sending rd address=0(exclusive)

             end 



	     starting_phase.drop_objection(this);
     endtask
endclass
