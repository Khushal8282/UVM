
`ifndef FIFO_BASE_TEST_SV
`define FIFO_BASE_TEST_SV


class fifo_base_test extends uvm_test;

    `uvm_component_utils(fifo_base_test)				//factory registration

    fifo_env env_h;							// env clas handle

    function new(string name="fifo_base_test",uvm_component parent);
       super.new(name,parent);
    endfunction :new

    function void build_phase(uvm_phase phase);
      env_h = fifo_env::type_id::create("env_h",this);
    endfunction :build_phase  
  
    function void end_of_elaboration_phase(uvm_phase phase);
      uvm_top.print_topology();

    endfunction

endclass

`endif
