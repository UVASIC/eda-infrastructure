# Toolchain smoke tests

[Back to README](../README.md)

Before starting work on a block, make sure the environment works on your machine.

Complete the appropriate installation guide first:

- [Windows (WSL2)](installation/windows.md)
- [macOS (Docker and XQuartz)](installation/macos.md)

macOS users should run all EDA commands inside the UVASIC Docker container. Ensure XQuartz is running before testing graphical applications.

## 1. RTL and verification

From the root of the infrastructure repository, enter the RTL development environment:

```bash
nix develop .#rtl
```

### Verify tool availability

```bash
python3 --version
verilator --version
verible-verilog-lint --version
iverilog -V
python3 -m pytest --version
python3 -c 'import cocotb; print(cocotb.__version__)'
```

Confirm that the tools are available and that their versions are consistent with the pinned environment.

### Verible lint

```bash
cd tests/mac

verible-verilog-lint mac.sv
echo $?
```

The linter should report no violations and return exit code `0`.

### Verilator lint

```bash
verilator --lint-only -Wall mac.sv
echo $?
```

The linter should report no violations and return exit code `0`. Normal informational messages are expected.

### Verilator functional simulation

```bash
make clean
make SIM=verilator
```

### Automated RTL checks

From the repository root, run:

```bash
nix develop --no-update-lock-file .#rtl --command make ci
```

The following Makefile targets are available:

| Target | Purpose |
|---|---|
| `make lint-style` | Lint all tracked and non-ignored Verilog and SystemVerilog source files |
| `make lint-rtl` | Check configured design hierarchies using Verilator |
| `make lint` | Execute both linting stages |
| `make test-verilator` | Execute the Verilator functional regression |
| `make test-icarus` | Execute the Icarus functional regression |
| `make test` | Execute both functional regressions |
| `make ci` | Execute all RTL checks |
| `make clean` | Remove generated simulation artifacts |

Contributors should run `make ci` within the RTL development environment before submitting a pull request.

GitHub Actions executes the same checks using the pinned Nix environment on every pull request and push to `main`.

Lint violations, syntax errors, and failed functional regressions cause the workflow to fail. Contributors should resolve these issues before merging their changes.

Physical implementation and fabrication signoff are currently validated separately.

### Icarus Verilog functional simulation

```bash
make clean
make SIM=icarus
```

Each simulator should report:

```text
TESTS=1 PASS=1 FAIL=0 SKIP=0
```

Our test uses a small signed INT8 MAC with a 32-bit accumulator. It checks 1,009 directed and randomized operations as well as reset behavior.

Both simulator tests have passed during the initial Windows and macOS toolchain validations.

### GTKWave graphical interface

If your environment supports graphical applications, launch GTKWave:

```bash
gtkwave
```

macOS users may explicitly select the X11 backend:

```bash
GDK_BACKEND=x11 gtkwave
```

A graphical GTKWave window should appear.

This verifies graphical application initialization. It does not constitute a complete waveform generation and inspection test.

For macOS graphical application troubleshooting, refer to the [macOS installation guide](installation/macos.md).

## 2. Physical design

Close any graphical applications, exit the RTL shell, and return to the root of the infrastructure repository.

Enter the ASIC development environment:

```bash
nix develop .#asic
```

### Verify tool availability

```bash
librelane --version
yosys -V
openroad -version
klayout -v
```

### LibreLane built-in smoke test

```bash
librelane --smoke-test
```

The built-in smoke test should complete successfully.

This validates the underlying ASIC implementation environment independently of UVASIC's own reference design.

### MAC RTL-to-GDSII implementation

From the root of the infrastructure repository:

```bash
cd tests/mac

librelane --pdk sky130A config.json
```

The first physical design run may need to download the PDK.

After implementation completes, locate the latest run:

```bash
run=$(ls -td runs/RUN* | head -1)

cat "$run/final/metrics.json"

find "$run/final" -name '*.gds'
```

The final run directory should contain implementation metrics and generated GDSII files.

### Reference implementation metrics

The following metrics were reproduced during the initial Windows and macOS toolchain validations:

| Metric | Reference result |
|---|---:|
| Target clock period | 50 ns |
| Standard cells | 1,368 |
| Die area | 0.0323317 mm² |
| Worst setup slack | +24.30 ns |
| Worst hold slack | +0.117 ns |
| RTL lint errors | 0 |
| Inferred latches | 0 |
| Unmapped instances | 0 |
| Synthesis errors | 0 |
| Setup violations | 0 |
| Hold violations | 0 |
| Antenna violations | 0 |
| Routing DRC errors | 0 |
| Magic DRC errors | 0 |
| KLayout DRC errors | 0 |
| LVS errors | 0 |
| Max-slew violations (worst corner) | 187 |
| Floating nets | 2 |

Compare your results against the reference implementation. Report unexpected differences rather than modifying pinned dependencies.

PDK revision enforcement is still pending, and identical results are not guaranteed across every execution environment.

### KLayout graphical inspection

If your environment supports graphical applications, open the generated layout:

```bash
klayout "$run/final/gds/mac.gds"
```

The MAC layout should appear in KLayout.

macOS users must keep XQuartz running during this step.

## 3. Report validation results

When reporting a new environment validation, include the following information:

```text
Date:
Host operating system:
Host architecture:
Installation method:
Container architecture (if applicable):
Nix version:
Repository commit:
PDK revision (if known):

RTL environment:
Verible lint:
Verilator lint:
Verilator simulation:
Icarus simulation:
GTKWave GUI:

ASIC environment:
LibreLane built-in smoke test:
MAC RTL-to-GDSII:
Reference metrics comparison:
KLayout GUI:

Warnings or errors:
Additional configuration:
```

Record the host architecture from your host terminal:

```bash
uname -s
uname -m
```

Container users should also run these commands inside the container.

Record the Nix version and repository commit:

```bash
nix --version
git rev-parse HEAD
git status --short
```

## 4. Validation limitations

The MAC is an implementation smoke test, not a tapeout-ready design.

The reference implementation still has max-slew violations, floating-net warnings and generic fallback timing constraints. IR-drop and power estimates are preliminary.

Successful smoke tests demonstrate that the tools are operational. They do not establish exhaustive functional verification, complete timing closure, fabrication signoff or Tiny Tapeout compatibility.

Do not commit reports, simulation builds, downloaded PDKs or entire run directories by default.

Report unexpected failures under [standardized EDA environment (#8)](https://github.com/UVASIC/eda-infrastructure/issues/8).
