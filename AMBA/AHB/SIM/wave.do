onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix unsigned /ahb_top/inf/Hclk
add wave -noupdate -radix unsigned /ahb_top/inf/Haddr
add wave -noupdate -radix unsigned /ahb_top/inf/H_write
add wave -noupdate -radix unsigned /ahb_top/inf/Hwdata
add wave -noupdate -radix unsigned /ahb_top/inf/H_ready
add wave -noupdate -radix unsigned /ahb_top/inf/H_burst
add wave -noupdate -radix unsigned /ahb_top/inf/burst_len
add wave -noupdate -radix unsigned /ahb_top/inf/H_trans
add wave -noupdate -radix unsigned /ahb_top/inf/H_rdata
add wave -noupdate -radix unsigned /ahb_top/inf/H_size
add wave -noupdate -radix unsigned /ahb_top/inf/NO_OF_BYTES
add wave -noupdate -radix unsigned /ahb_top/inf/H_resp
add wave -noupdate -radix unsigned /ahb_top/inf/Hwrite
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {48 ns} 0}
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
WaveRestoreZoom {0 ns} {500 ns}
