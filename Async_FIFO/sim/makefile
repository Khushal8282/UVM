work:
	vlib work
comp:
	vlog ../RTL/async_fifo.sv ../TEST/fifo_pkg.sv ../TOP/fifo_top.sv +incdir+../ENV +incdir+../TEST
sim:
	vsim -novopt tb_top -c -do "run -all; exit"



