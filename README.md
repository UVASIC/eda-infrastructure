# UVASIC EDA Infrastructure

**Toolchain v0.1.0-preview — December 2026**

This repository contains the tools we use to design, verify and physically implement digital ASICs. Our goal is to make it easy for everyone on the team to start contributing without having to figure out the EDA setup on their own. It should also be possible for future members to reproduce our work without relying on the founding team.

We use Nix to manage tool versions and dependencies. The `flake.nix` file defines our environment, and `flake.lock` keeps its dependencies pinned. Please don't update the lock file or install different versions of the EDA tools independently; open an issue if something isn't working.

## Getting started

Select the installation guide for your platform:

- [Windows (WSL2)](docs/installation/windows.md)
- [macOS (Docker)](docs/installation/macos.md)
- [Linux](docs/installation/linux.md)

After installation, complete the
[smoke tests](docs/smoke-tests.md).


## Tools we use

These are the versions observed on our initial WSL machine. The lock file is the source of truth for the actual Nix dependencies.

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
| GTKWave, Graphviz | Included; workflows not yet tested | Waveforms and diagrams |

LibreLane is pinned to commit `2ff4595bd57f4135ae3065e9e1618f717a1894b5`; the observed Yosys commit was `7326bb7d6641500ecb285c291a54a662cb1e76cf`. Our SKY130A PDK was revision `8afc8346a57fe1ab7934ba5a6056ea8b43078e71`. Explicit PDK revision enforcement is still pending.


## How we work

- Write SystemVerilog and follow the [lowRISC coding conventions](https://github.com/lowRISC/style-guides/blob/master/VerilogCodingStyle.md). Use Verible to help with linting and formatting, but review the style guide; not every rule is enforced by default.
- Use Verilator and cocotb to verify blocks; use Icarus when a second simulator is helpful.
- Use LibreLane for ASIC implementation. Quartus or Vivado may still be useful for FPGA work, but they are not our standard ASIC flow.
- Keep source code, specifications, tests and configuration in Git. Make changes on branches and submit pull requests for review.
- Discuss toolchain upgrades before changing pinned dependencies. Rerun the smoke tests whenever the environment changes.

## What we've tested so far

On December 22, 2026, we completed the initial toolchain validation on WSL2:

- LibreLane's built-in smoke test passed in both the original and UVASIC ASIC shells (80/80 stages, antenna, DRC and LVS).
- The RTL-only shell loaded the expected tool versions; both linters and both cocotb simulator runs passed in the ASIC shell.
- Our MAC completed RTL-to-GDSII, and its layout was opened in KLayout. At a 50 ns clock target, there were no reported setup, hold, antenna, routing/Magic/KLayout DRC or LVS violations. The run reported 1,368 standard cells, 0.0323317 mm² die area, +24.30 ns worst setup slack and +0.117 ns worst hold slack.

The MAC still has max-slew violations (187 at the worst corner), floating-net warnings and generic fallback timing constraints. IR-drop and power estimates are preliminary. It's a good toolchain test, but not an exhaustive verification or fabrication signoff, and we have not yet demonstrated Tiny Tapeout compatibility.

## Founder testing and next steps

Please share your operating system, architecture (`uname -s; uname -m`), Nix version, which shell you tested, whether the simulators passed, and any error logs. If you're working on physical design, also run the LibreLane smoke test. Keep errors in the issue tracker rather than working around them by changing packages individually.

- [ ] Reproduce the RTL-only smoke test and ASIC flow on another founder's x86-64 Linux/WSL machine.
- [ ] Evaluate macOS and ARM support.
- [ ] Add pyuvm and validate it with a testbench.
- [ ] Enforce PDK revision pinning and validate Tiny Tapeout integration.
- [ ] Add standardized project Makefile targets and CI.

Track progress on [RTL-to-GDSII flow (#1)](https://github.com/UVASIC/eda-infrastructure/issues/1) and [standardized EDA environment (#8)](https://github.com/UVASIC/eda-infrastructure/issues/8).

## Useful resources

- [Microsoft WSL installation](https://learn.microsoft.com/en-us/windows/wsl/install)
- [LibreLane documentation](https://librelane.readthedocs.io/en/latest/)
- [Nix develop reference](https://nix.dev/manual/nix/2.35/command-ref/new-cli/nix3-develop)
- [cocotb documentation](https://docs.cocotb.org/en/stable/)
