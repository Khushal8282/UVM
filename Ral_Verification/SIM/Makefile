#makefile

cc:
  vlib work
log:
  vlog ../RTL/ral_registers.sv ../TEST/ral_pkg.sv ../TOP/ral_top.sv +incdir+../ENV/env +incdir+../ENV/register_files +incdir+../TEST
sim:
  vsim -novopt top
