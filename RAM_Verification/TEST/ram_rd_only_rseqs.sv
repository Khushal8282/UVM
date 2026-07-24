class ram_rd_only_rseqs extends ram_base_rseqs;

   `uvm_object_utils(ram_rd_only_rseqs)

    //ram_rtrans trans_h;
   
    function new (string name = "ram_rd_only_rseqs");
       super.new(name);
    endfunction
 
 task body();
  repeat(60) begin
   //`uvm_do(trans);
   //`uvm_do_with(trans with {wr_addr<7;});
   trans_h=ram_rtrans::type_id::create("trans_h");
   start_item(trans_h);
   assert (trans_h.randomize()with {rd_enb == 1'b1;});
   finish_item(trans_h);
  end
 endtask 

endclass	