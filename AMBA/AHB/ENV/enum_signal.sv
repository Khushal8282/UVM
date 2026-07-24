`ifndef enumsignal_sv
`define enumsignal_sv


typedef enum bit {READ,WRITE} Hcontrol_signal_t;
typedef enum bit [1:0] {IDLE,BUSY,NONSEQ,SEQ} Htrans_type_t;
typedef enum bit [1:0] {FIXED,INCR,WRAP} Hburst_type_t;
typedef enum bit {OKAY,ERROR} Hresp_t;

`endif
