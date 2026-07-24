

`ifndef FIFO_NRML_TESTCASE_SV
`define FIFO_NRML_TESTCASE_SV

class fifo_nrml_testcase extends fifo_base_test;

   `uvm_component_utils(fifo_nrml_testcase)

   fifo_nrml_seqs seqs_h;

   function new(string name="fifo_nrml_testcase",uvm_component parent);
     super.new(name,parent);
   endfunction

   task run_phase(uvm_phase phase);
    phase.raise_objection(this);
     $display("*******************raise****************************");
      seqs_h= fifo_nrml_seqs::type_id::create("seqs_h");
      seqs_h.start(env_h.agent_h.seqr_h);
     $display("*******************drop****************************");
    phase.drop_objection(this);
   endtask


endclass   
`endif
