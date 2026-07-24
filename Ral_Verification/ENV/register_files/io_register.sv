class io_register extends uvm_reg;
  
  rand uvm_reg_field addr;
  
  `uvm_object_utils(io_register);
  
  function new (string name = "io_register");
    super.new(name, 32, UVM_NO_COVERAGE);        // 32 => Register Width
  endfunction
  
  function void build();    
   
    addr=uvm_reg_field::type_id::create("addr");
    addr.configure(this,32,0,"RW",0,0,1,1,0);
    
  endfunction
endclass