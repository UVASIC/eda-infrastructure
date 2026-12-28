
# UVASIC EDA Infrastructure

**Toolchain v0.1.0-preview — December 2026**

This repository contains the tools we use to design, verify and physically implement digital ASICs. Our goal is to make it easy for everyone on the team to start contributing without having to figure out the EDA setup on their own. It should also be possible for future members to reproduce our work without relying on the founding team.

We use Nix to manage tool versions and dependencies. The `flake.nix` file defines our environment, and `flake.lock` keeps its dependencies pinned. Please don't update the lock file or install different versions of the EDA tools independently; open an issue if something isn't working.

## Getting started

Select the installation guide for your platform:

| Platform | Installation guide | Status |
|---|---|---|
| Windows (x86-64) | [WSL2 and Nix](docs/installation/windows.md) | Initially validated |
| macOS (Apple Silicon) | [Docker, Nix and XQuartz](docs/installation/macos.md) | Initially validated |
| Native Linux (x86-64) | Pending | Not yet independently validated |
| Native ARM64 | Pending | Not yet validated |

The macOS installation uses Docker to run the existing x86-64 Linux toolchain through emulation. XQuartz is used to display graphical EDA applications while keeping the applications themselves within the pinned Nix environment.

After installation, complete the [smoke tests](docs/smoke-tests.md) before beginning development.

## Development environments

We provide two development environments:

| Command | What it's for |
|---|---|
| `nix develop` or `nix develop .#rtl` | RTL, simulation, verification and onboarding |
| `nix develop .#asic` | RTL tools plus synthesis, place and route, and physical verification |

macOS users should execute these commands from inside their Docker container.

## Tools we use

These are the versions observed during our initial WSL2 validation. The lock file is the source of truth for the actual Nix dependencies.

| Tool | Version | Purpose |
|---|---|---|
| Nix | 2.35.4 | Environment and dependency management |
| Python | 3.13.9 | Testbenches and scripting |
| GNU Make | 4.4.1 | Running builds and tests |
| Verilator | 5.044 | Primary RTL simulator and lint |
| Icarus Verilog | 13.0 (development snapshot) | Secondary simulator |
| Verible | v0.0-4023-gc1271a00 | SystemVerilog lint and formatting |
| cocotb | 2.0.1 | Functional verification |
| pytest | 8.4.2 | Python testing |
| LibreLane | 3.0.19 | RTL-to-GDSII flow |
| Yosys | 0.62 | Synthesis |
| OpenROAD | dcf36133a369abc8f3c5e5738cd4d82e4903c0e0 | Physical implementation |
| KLayout | 0.30.7 | Layout inspection |
| GTKWave | Included; GUI launch validated on macOS | Waveform inspection |
| Graphviz | Included; workflow not yet tested | Diagram generation |

LibreLane is pinned to commit `2ff4595bd57f4135ae3065e9e1618f717a1894b5`; the observed Yosys commit was `7326bb7d6641500ecb285c291a54a662cb1e76cf`. Our initial SKY130A PDK was revision `8afc8346a57fe1ab7934ba5a6056ea8b43078e71`. Explicit PDK revision enforcement is still pending.

## How we work

- Write SystemVerilog and follow the [lowRISC coding conventions](https://github.com/lowRISC/style-guides/blob/master/VerilogCodingStyle.md). Use Verible to help with linting and formatting, but review the style guide; not every rule is enforced by default.
- Use Verilator and cocotb to verify blocks; use Icarus when a second simulator is helpful.
- Use LibreLane for ASIC implementation. Quartus or Vivado may still be useful for FPGA work, but they are not our standard ASIC flow.
- Run EDA tools, including graphical EDA applications, from the pinned Nix environment. Host-installed editors and display servers may be used without affecting the EDA toolchain.
- Keep source code, specifications, tests and configuration in Git. Make changes on branches and submit pull requests for review.
- Discuss toolchain upgrades before changing pinned dependencies. Rerun the smoke tests whenever the environment changes.

## What we've tested so far

### Windows (WSL2)

On December 22, 2026, we completed the initial toolchain validation on WSL2 using Ubuntu 24.04 (x86-64):

- LibreLane's built-in smoke test passed in both the original and UVASIC ASIC shells (80/80 stages, antenna, DRC and LVS).
- The RTL-only shell loaded the expected tool versions; both linters and both cocotb simulator runs passed in the ASIC shell.
- Our MAC completed RTL-to-GDSII, and its layout was opened in KLayout.

### macOS (Docker and XQuartz)

On December 28, 2026, we completed initial toolchain validation on an Apple Silicon Mac using Docker, x86-64 emulation, Nix and authenticated XQuartz forwarding.

The following were validated:

- RTL and ASIC development environments.
- Verible and Verilator linting, both returning exit code 0.
- Verilator and Icarus functional simulation using cocotb, both reporting `TESTS=1 PASS=1 FAIL=0 SKIP=0`.
- GTKWave graphical application launch through XQuartz.
- LibreLane's built-in smoke test.
- MAC RTL-to-GDSII implementation.
- KLayout graphical layout inspection through XQuartz.

The existing x86-64 Linux flake was reused without requiring a separate macOS dependency configuration.

### Cross-platform implementation results

The MAC implementation reproduced the reported WSL2 reference metrics on macOS.

| Metric | Windows (WSL2) | macOS (Docker) |
|---|---:|---:|
| Target clock period | 50 ns | 50 ns |
| Standard cells | 1,368 | 1,368 |
| Die area | 0.0323317 mm² | 0.0323317 mm² |
| Worst setup slack | +24.30 ns | +24.30 ns |
| Worst hold slack | +0.117 ns | +0.117 ns |
| Setup violations | 0 | 0 |
| Hold violations | 0 | 0 |
| Antenna violations | 0 | 0 |
| Routing DRC errors | 0 | 0 |
| Magic DRC errors | 0 | 0 |
| KLayout DRC errors | 0 | 0 |
| LVS errors | 0 | 0 |
| Max-slew violations (worst corner) | 187 | 187 |

The MAC still has max-slew violations, floating-net warnings and generic fallback timing constraints. IR-drop and power estimates are preliminary.

Matching implementation metrics demonstrate initial cross-platform reproducibility but do not establish bit-for-bit artifact equivalence. This is a toolchain smoke test, not exhaustive verification or fabrication signoff. Tiny Tapeout compatibility has not yet been demonstrated.

### Known macOS limitations

- The current installation uses x86-64 emulation rather than native ARM64 execution.
- Nix syscall filtering must be disabled inside the tested emulated container. This reduces one layer of Nix build security.
- Graphical applications require XQuartz to remain running.
- Fontconfig initialization requires additional configuration in the minimal Linux container.

See the [macOS installation guide](docs/installation/macos.md) for configuration instructions.

## Founder testing and next steps

Please share your host operating system, host architecture (`uname -s; uname -m`), Nix version, which shell you tested, whether the simulators passed, and any error logs. Container users should also report the container architecture.

If you're working on physical design, also run the LibreLane smoke test. Keep errors in the issue tracker rather than working around them by changing packages individually.

- [x] Complete initial toolchain validation on Windows using WSL2.
- [x] Validate macOS through Docker, x86-64 emulation and XQuartz.
- [x] Reproduce the reference MAC implementation metrics on macOS.
- [ ] Reproduce the RTL-only smoke test and ASIC flow on another founder's x86-64 Linux/WSL machine.
- [ ] Standardize macOS container initialization and startup.
- [ ] Standardize Fontconfig configuration for graphical applications.
- [ ] Evaluate native ARM64 Linux and macOS support.
- [ ] Add pyuvm and validate it with a testbench.
- [ ] Enforce PDK revision pinning and validate Tiny Tapeout integration.
- [ ] Add standardized project Makefile targets and CI.

Track progress on [RTL-to-GDSII flow (#1)](https://github.com/UVASIC/eda-infrastructure/issues/1) and [standardized EDA environment (#8)](https://github.com/UVASIC/eda-infrastructure/issues/8).

## Useful resources

- [Microsoft WSL installation](https://learn.microsoft.com/en-us/windows/wsl/install)
- [Docker Desktop for macOS](https://docs.docker.com/desktop/setup/install/mac-install/)
- [XQuartz](https://www.xquartz.org/)
- [LibreLane documentation](https://librelane.readthedocs.io/en/latest/)
- [Nix develop reference](https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-develop)
- [cocotb documentation](https://docs.cocotb.org/en/stable/)
