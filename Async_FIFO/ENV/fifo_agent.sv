

`ifndef FIFO_AGENT_SV
`define FIFO_AGENT_SV

class fifo_agent extends uvm_agent;
  
   `uvm_component_utils(fifo_agent)
	
    virtual fifo_inf vif;   
  
    fifo_drv drv_h;
    fifo_mon mon_h;
    fifo_seqr seqr_h;

    function new(string name="fifo_agent",uvm_component parent);
       super.new(name,parent);
    endfunction : new

    function void build_phase( uvm_phase phase);
       drv_h  = fifo_drv::type_id::create("drv_h",this);
       mon_h  = fifo_mon::type_id::create("fifo_mon",this);
       seqr_h = fifo_seqr::type_id::create("seqr_h",this);

       if(!uvm_config_db#(virtual fifo_inf)::get(this,"","vif",vif)) begin
         `uvm_fatal("AGENT","VIRTUAL interface is failed");
          end
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
       drv_h.seq_item_port.connect(seqr_h.seq_item_export);
       // provide virtual interface to driver and monitor
       drv_h.vif = vif;
       drv_h.vif = vif;
       mon_h.vif = vif;
       mon_h.vif = vif;       

    endfunction : connect_phase	    

endclass

`endif
