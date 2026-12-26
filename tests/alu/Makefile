SIM ?= verilator
TOPLEVEL_LANG = verilog

VERILOG_SOURCES = $(CURDIR)/std_param.sv
VERILOG_SOURCES += $(CURDIR)/full_adder.sv
VERILOG_SOURCES += $(CURDIR)/ripple_carry_adder.sv
VERILOG_SOURCES += $(CURDIR)/alu.sv


COCOTB_TOPLEVEL = alu
COCOTB_TEST_MODULES = test_alu

include $(shell cocotb-config --makefiles)/Makefile.sim
