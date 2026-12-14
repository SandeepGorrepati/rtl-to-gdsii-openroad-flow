export DESIGN_NAME = alu
export PLATFORM = sky130hd
design_dir := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))
export VERILOG_FILES = $(design_dir)../rtl/alu.v
export SDC_FILE = $(design_dir)alu.sdc
export CORE_UTILIZATION = 30
export PLACE_DENSITY = 0.5
