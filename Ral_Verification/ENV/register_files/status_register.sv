class status_register extends uvm_reg;
  
  rand uvm_reg_field status;
  rand uvm_reg_field mask;
  
  `uvm_object_utils(status_register);
  
  function new (string name = "status_register");
    super.new(name, 32, UVM_NO_COVERAGE);        // 32 => Register Width
  endfunction
  
  function void build();
    status = uvm_reg_field::type_id::create("status");
    status.configure(.parent(this),
                     .size(16),
                     .lsb_pos(0),
                     .access("RW"), 
                     .volatile(0),
                     .reset(0),
                     .has_reset(1),
                     .is_rand(1),
                     .individually_accessible(0));
                     
    mask=uvm_reg_field::type_id::create("mask");
    mask.configure(this,16,16,"RW",0,0,1,1,0);
  endfunction
endclass