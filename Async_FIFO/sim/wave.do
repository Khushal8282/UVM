onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix unsigned /tb_top/dut/write_clk
add wave -noupdate -radix unsigned /tb_top/dut/reset_n
add wave -noupdate -radix unsigned /tb_top/dut/wr_enb
add wave -noupdate -radix unsigned -childformat {{{/tb_top/dut/data_in[7]} -radix unsigned} {{/tb_top/dut/data_in[6]} -radix unsigned} {{/tb_top/dut/data_in[5]} -radix unsigned} {{/tb_top/dut/data_in[4]} -radix unsigned} {{/tb_top/dut/data_in[3]} -radix unsigned} {{/tb_top/dut/data_in[2]} -radix unsigned} {{/tb_top/dut/data_in[1]} -radix unsigned} {{/tb_top/dut/data_in[0]} -radix unsigned}} -subitemconfig {{/tb_top/dut/data_in[7]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[6]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[5]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[4]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[3]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[2]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[1]} {-height 15 -radix unsigned} {/tb_top/dut/data_in[0]} {-height 15 -radix unsigned}} /tb_top/dut/data_in
add wave -noupdate -radix unsigned /tb_top/dut/almost_full
add wave -noupdate -radix unsigned /tb_top/dut/full
add wave -noupdate -radix unsigned /tb_top/dut/read_clk
add wave -noupdate -radix unsigned /tb_top/dut/rd_enb
add wave -noupdate -radix unsigned /tb_top/dut/data_out
add wave -noupdate -radix unsigned /tb_top/dut/empty
add wave -noupdate -radix unsigned /tb_top/dut/almost_empty
add wave -noupdate -radix unsigned /tb_top/dut/write_pointer
add wave -noupdate -radix unsigned /tb_top/dut/read_pointer
add wave -noupdate -radix unsigned /tb_top/dut/mem
add wave -noupdate -radix unsigned /tb_top/dut/i
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {146 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {342 ns}
