class ahb_base_test extends uvm_test;

  //factory registration
    `uvm_component_utils(ahb_base_test);

  //create the handle
    ahb_env env_h;

  //master siganl
    ahb_base_master_seqs ahb_master_seq_h;
    ahb_base_master_seqs1 ahb_master_seq_h1;
    ahb_config cfg_h;

  //slave signal
    ahb_slave_base_seqs s_seqs_h;
    ahb_config config_h;

  //interface handle
    virtual ahb_if vif;


  //method overriding
     function new(string name = "ahb_base_test" , uvm_component parent = null);
            super.new(name,parent);
     endfunction



  //build phase
     function void build_phase(uvm_phase phase);
	     super.build_phase(phase);
  
  //create config object
     cfg_h = ahb_config::type_id::create("cfg_h");

 if(!uvm_config_db#(virtual ahb_if)::get(this,"","vif",vif))
    begin
       	`uvm_fatal("MASTR AGENT","THE VIRTUAL INTERFACE GET FAIL");
  end


   //slave_config
   //create config_h
      config_h = ahb_config::type_id::create("config_h");
      config_h.is_active = UVM_ACTIVE;
		
   //config db set method for configrable class
      uvm_config_db #(ahb_config)::set(this,"*","ahb_config",config_h);

   //put data in interface
      cfg_h.vif = vif;

   //config data_base set
      uvm_config_db#(ahb_config)::set(this,"*","ahb_config",cfg_h);

   //env_handle
      env_h = ahb_env::type_id::create("env_h",this);

  //slave handle
     s_seqs_h = ahb_slave_base_seqs::type_id::create("s_seqs_h",this);


   //master_seq_handle    create config object
      ahb_master_seq_h = ahb_base_master_seqs::type_id::create("ahb_master_seq_h",this);
      ahb_master_seq_h1 = ahb_base_master_seqs1::type_id::create("ahb_master_seq_h1",this);

    endfunction

   //run_phase
      task run_phase(uvm_phase phase);
           uvm_top.print_topology();
	   phase.raise_objection(this,"-----------------start_operation----------------");
	 	fork
			//ahb_master_seq_h.start(env_h.m_agent_h.mseqr_h);
			ahb_master_seq_h1.start(env_h.m_agent_h.mseqr_h);
			s_seqs_h.start(env_h.s_agent_h.s_seqr_h);

		join
	           #200;
        	   phase.drop_objection(this,"-------------drop operation-----------");
   
       endtask

endclass	
	
