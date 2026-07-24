`ifndef param_sv
 `define param_sv  
 
 //master
`define AHB_MSTR_ADDR 32
`define AHB_MSTR_DATA 32
`define BYTES 8
`define BURST_LEN 5

//slave
`define AHB_SLAVE_ADDR_WIDTH 32
`define AHB_SLAVE_DATA_WIDTH 32
`define AHB_SLAVE_TRANS_SIZE 2
`define AHB_SLAVE_SIZE 3
`define AHB_BURST_LENGTH 5

`endif
