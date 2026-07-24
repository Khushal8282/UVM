
class reg_model_env extends uvm_env;
  
  agent      agnt;
  reg_model  regmodel;   
  adapter    m_adapter;
  
  `uvm_component_utils(reg_model_env)
  
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agnt = agent::type_id::create("agnt", this);
    regmodel = reg_model::type_id::create("regmodel", this);
    regmodel.build();
    m_adapter = adapter::type_id::create("m_adapter",, get_full_name());
  endfunction : build_phase
  
  function void connect_phase(uvm_phase phase);
     
    regmodel.default_map.set_sequencer( .sequencer(agnt.seqrh), .adapter(m_adapter) );
    regmodel.default_map.set_base_addr('h400);        
    //regmodel.add_hdl_path("tbench_top.DUT");
  endfunction : connect_phase

endclass : reg_model_env