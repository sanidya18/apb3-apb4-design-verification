# QuestaSim. Run from this folder: make
INC = +incdir+../rtl +incdir+../uvm
SRC = ../uvm/defines_apb.sv ../uvm/intf_apb.sv ../uvm/Package_apb.sv ../uvm/top_apb.sv

APB_uvm:
	vlib work
	vlog -work work +acc +cover -sv $(INC) $(SRC)
	vsim -coverage -c -do "log -r /*; coverage save -onexit apb_uvm.ucdb; run -all; exit" -l apb_uvm.log work.top_apb

clean:
	rm -rf work transcript *.log *.wlf *.ucdb

.PHONY: APB_uvm clean
