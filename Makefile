SHELL := bash
.SHELLFLAGS := -e -o pipefail -c

.PHONY: lint lint-style lint-rtl test test-verilator test-icarus ci clean
.NOTPARALLEL:

lint: lint-style lint-rtl

lint-style:
	git ls-files -z --cached --others --exclude-standard -- '*.v' '*.sv' | \
		xargs -0 -r verible-verilog-lint --lint_fatal=true --parse_fatal=true

lint-rtl:
	verilator --lint-only -Wall --top-module mac tests/mac/mac.sv

test-verilator:
	$(MAKE) -C tests/mac SIM=verilator clean
	$(MAKE) -C tests/mac SIM=verilator

test-icarus:
	$(MAKE) -C tests/mac SIM=icarus clean
	$(MAKE) -C tests/mac SIM=icarus

test: test-verilator test-icarus

ci: lint test

clean:
	$(MAKE) -C tests/mac clean
