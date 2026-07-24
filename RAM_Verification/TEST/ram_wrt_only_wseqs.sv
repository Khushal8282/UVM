class ram_wrt_only_wseqs extends ram_base_wseqs;

   `uvm_object_utils(ram_wrt_only_wseqs)

    //ram_wtrans trans_h;
   
    function new (string name = "ram_wrt_only_wseqs");
       super.new(name);
    endfunction
 
 task body();
  repeat(60) begin
   //`uvm_do(trans);
   //`uvm_do_with(trans with {wr_addr<7;});
   trans_h=ram_wtrans::type_id::create("trans_h");
   start_item(trans_h);
   assert (trans_h.randomize() with {wr_enb == 1'b1;});
   finish_item(trans_h);
  end
 endtask 

endclass	