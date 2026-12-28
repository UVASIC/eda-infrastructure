
## Running the smoke tests

Before starting work on a block, make sure the environment works on your machine.

### RTL and verification

Enter the RTL shell from the root of this repository. Run:

```bash
python3 --version
verilator --version
verible-verilog-lint --version
python3 -m pytest --version
python3 -c 'import cocotb; print(cocotb.__version__)'
cd tests/mac
verible-verilog-lint mac.sv
verilator --lint-only -Wall mac.sv
make SIM=verilator
make clean
make SIM=icarus
```

Both linters should finish without violations, and each simulator should report `TESTS=1 PASS=1 FAIL=0 SKIP=0`. Our test uses a small signed INT8 MAC with a 32-bit accumulator; it checks 1,009 directed and randomized operations as well as reset behavior. We have validated this test in the ASIC shell; reproducing it in the RTL-only shell is part of the preview.

### Physical design

Exit the RTL shell, return to the repository root if needed, and enter the ASIC shell:

```bash
nix develop .#asic
librelane --version
yosys -V
openroad -version
librelane --smoke-test
```

Then run the MAC through physical implementation:

```bash
cd tests/mac
librelane --pdk sky130A config.json
run=$(ls -td runs/RUN* | head -1)
cat "$run/final/metrics.json"
find "$run/final" -name '*.gds'
```

If your system supports graphical applications, view the layout in KLayout:

```bash
klayout "$(find "$run/final" -name '*.gds' | head -1)"
```

The first physical design run may need to download the PDK. The MAC is an implementation smoke test, not a tapeout-ready design. Don't commit reports, simulation builds, downloaded PDKs or entire run directories by default.