vlib work
vlog ../RTL/async_fifo.sv ../TEST/fifo_pkg.sv ../TOP/fifo_top.sv +incdir+../ENV +incdir+../TEST
vsim -novopt tb_top
do wave.do
run -all