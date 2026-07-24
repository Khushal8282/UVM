class reg_base_sequence extends uvm_sequence;

  `uvm_object_utils(reg_base_sequence)
  
  reg_model regmodel;
  
  function new (string name = "");
    super.new(name);
  endfunction
  
  task body;
    uvm_status_e status;
    uvm_reg_data_t incoming;
    
    bit [31:0] rdata;
    
    if (starting_phase != null)
      starting_phase.raise_objection(this);
    
      regmodel.control.write(status, 32'hAAAA);
      regmodel.status.write(status, 32'hAAAA);
      regmodel.io.write(status, 32'AAAA);
      regmodel.mem.write(status, 32'AAAA);
      
      regmodel.control.read(status, rdata);
      regmodel.status.read(status, rdata);
      regmodel.io.read(status, rdata);
      regmodel.mem.read(status, rdata);
      
    if (starting_phase != null)
      starting_phase.drop_objection(this);  
  
  endtask
endclass     