

`ifndef FIFO_NRML_SEQS_SV
`define FIFO_NRML_SEQS_SV

class fifo_nrml_seqs extends fifo_base_seqs;

   `uvm_object_utils(fifo_nrml_seqs)

   function new(string name="fifo_nrml_seqs");
      super.new(name);
   endfunction

   task body();
    	   
     repeat(16) begin	   
     `uvm_do_with(trans_h, {trans_h.wr_enb == 1'b1;});
      end
     repeat(10) begin
     `uvm_do_with(trans_h, {trans_h.rd_enb == 1'b1;});
      end
         
   endtask

endclass

`endif
