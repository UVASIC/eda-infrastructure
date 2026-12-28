SIM ?= verilator
TOPLEVEL_LANG = verilog

VERILOG_SOURCES = $(CURDIR)/mac.sv

COCOTB_TOPLEVEL = mac
COCOTB_TEST_MODULES = test_mac

include $(shell cocotb-config --makefiles)/Makefile.sim
