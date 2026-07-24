


`ifndef FIFO_MON_SV
`define FIFO_MON_SV

class fifo_mon extends uvm_monitor;
 
    // Factory registration    	
    `uvm_component_utils(fifo_mon)

    // Analysis port for transation between monitor and scoreboard
     uvm_analysis_port #(fifo_trans) mon_2_sb_port;

     fifo_trans trans_h;

     // virtual interface
     virtual fifo_inf vif;

     //function new constructor
    function new(string name="fifo_mon",uvm_component parent);
      super.new(name,parent);
      trans_h = new();
    endfunction :new

    function void build_phase (uvm_phase phase);
      super.build_phase(phase); 
      mon_2_sb_port = new("mon_2_sb_port",this);
    endfunction :build_phase

    task run_phase(uvm_phase phase);
      forever begin    
        sample_data();
	end
    endtask :run_phase		
    

    // this task is for sample data from dut (via interface) to monitor
    task sample_data();
      fork
       write_mon();
       read_mon();
      join_any
     $display($time,"MONITOR.wr_enb=%0d\t\twr_data=%0d\t\trd_enb=%0d\t\trd_data=%0d",trans_h.wr_enb,trans_h.wr_data,trans_h.rd_enb,trans_h.rd_data);
    endtask : sample_data 
       
    
    // When write enable is high then write signals are sampled from dut to monitor
    task write_mon();
      @(posedge vif.wclk);	      
       if (vif.wr_enb ) begin	    
        trans_h.wr_enb   = vif.wr_enb;
        trans_h.wr_data  = vif.wr_data;
	trans_h.fifo_full= vif.fifo_full;
	mon_2_sb_port.write(trans_h);
       end
    endtask :write_mon


    // When read enable is high then read signals are sampled from dut to monitor
    task read_mon(); 	    
      @(posedge vif.rclk);
       if (vif.rd_enb) begin 	
        trans_h.rd_enb    = vif.rd_enb;
        trans_h.rd_data   = vif.rd_data;
        trans_h.fifo_empty= vif.fifo_empty;	
	mon_2_sb_port.write(trans_h);
      end
     endtask :read_mon

endclass

`endif








	    
