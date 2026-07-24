vlog -sv run.sv +incdir+C:/questasim_10.4e/verilog_src/uvm-1.1d/src
vsim axi_top -sv_lib C:/questasim_10.4e/uvm-1.1c/win32/uvm_dpi  +TESTNAME=axi_multiple_wr_rd_write_then_read_test
do wave.do
run -all

#vlog -sv run.sv +incdir+C:/questasim_10.4e/verilog_src/uvm-1.1d/src
#vopt work.axi_top +cover=fcbest -o axi_multiple_wr_rd_write_then_read_test
#vsim -coverage axi_multiple_wr_rd_write_then_read_test -sv_lib C:/questasim_10.4e/uvm-1.1c/win32/uvm_dpi  +TESTNAME=axi_multiple_wr_rd_write_then_read_test
#coverage save -onexit run.ucdb




 

