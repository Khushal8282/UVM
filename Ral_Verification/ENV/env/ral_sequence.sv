class ral_sequence extends uvm_sequence#(seq_item);
  
  `uvm_object_utils(ral_sequence)
  
  function new(string name = "ral_sequence");
    super.new(name);
  endfunction
  
/*   `uvm_declare_p_sequencer(sequencer) */
  
  virtual task body();
   /*repeat(2) */ begin
    `uvm_create(req);
    wait_for_grant();
    `uvm_rand_send(req);
    wait_for_item_done();
   

/*   req = seq_item::type_id::create("req");
    wait_for_grant();
    req.randomize();
    send_request(req);
    wait_for_item_done(); */
   end 
  endtask
endclass