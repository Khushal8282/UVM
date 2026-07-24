onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /axi_top/intf/master_drv/master_drv_event
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awsize
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awlen
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awburst
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awready
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awvalid
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awid
add wave -noupdate -group WRITE_ADDR_CH /axi_top/intf/master_drv/awaddr
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wready
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wid
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wvalid
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wlast
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wstrb
add wave -noupdate -group WRITE_DATA_CH /axi_top/intf/master_drv/wdata
add wave -noupdate -group WRITE_RSP_CH /axi_top/intf/master_drv/bid
add wave -noupdate -group WRITE_RSP_CH /axi_top/intf/master_drv/bvalid
add wave -noupdate -group WRITE_RSP_CH /axi_top/intf/master_drv/bresp
add wave -noupdate -group WRITE_RSP_CH /axi_top/intf/master_drv/bready
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arsize
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arlen
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arburst
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arready
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arvalid
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/arid
add wave -noupdate -group READ_ADDR_CH /axi_top/intf/master_drv/araddr
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rlast
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rid
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rresp
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rvalid
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rdata
add wave -noupdate -group READ_DATA_CH /axi_top/intf/master_drv/rready
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 275
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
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
WaveRestoreZoom {0 ns} {218 ns}
