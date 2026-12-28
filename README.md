# UVASIC EDA Infrastructure

**Toolchain v0.1.0-preview — December 2026**

This repository contains the tools we use to design, verify and physically implement digital ASICs. Our goal is to make it easy for everyone on the team to start contributing without having to figure out the EDA setup on their own. It should also be possible for future members to reproduce our work without relying on the founding team.

We use Nix to manage tool versions and dependencies. The `flake.nix` file defines our environment, and `flake.lock` keeps its dependencies pinned. Please don't update the lock file or install different versions of the EDA tools independently; open an issue if something isn't working.

## Getting started

The initial toolchain has been tested on Windows using WSL2 and Ubuntu 24.04 (x86-64). Native x86-64 Linux should be our next supported platform. We haven't validated macOS or ARM yet, and the current flake only exposes an x86-64 Linux environment. If you're on one of those platforms, reach out to the infrastructure team before following the guide.

### 1. Set up WSL (Windows only)

If you don't already have Ubuntu, open PowerShell and run:

```powershell
wsl --install -d Ubuntu-24.04
```

Follow the prompts, restart if needed, and confirm that Ubuntu is using WSL2:

```powershell
wsl -l -v
```

Open Ubuntu and set up your Linux username and password. Keep UVASIC repositories in your Linux home directory (`~/UVASIC`) rather than on the Windows drive (`/mnt/c/`).

### 2. Install Nix

In Ubuntu, check that systemd is running and install Git and curl:

```bash
ps -p 1 -o comm=
sudo apt update
sudo apt install -y git curl
```

The first command should print `systemd`. If it doesn't, see the [WSL systemd guide](https://learn.microsoft.com/en-us/windows/wsl/systemd). Install Nix using the [LibreLane installation instructions](https://librelane.readthedocs.io/en/latest/installation/nix_installation/installation_win.html):

```bash
curl --proto '=https' --tlsv1.2 -fsSL https://artifacts.nixos.org/nix-installer | sh -s -- install --no-confirm --extra-conf "
  extra-substituters = https://nix-cache.fossi-foundation.org
  extra-trusted-public-keys = nix-cache.fossi-foundation.org:3+K59iFwXqKsL7BNu6Guy0v+uTlwsxYQxjspXzqLYQs=
  extra-experimental-features = nix-command flakes
"
```

This sets up Nix and the binary cache used for LibreLane's EDA dependencies. If you already have Nix installed, follow the existing-installation section of the LibreLane guide instead of installing it again. Close and reopen Ubuntu, then run:

```bash
nix --version
nix config check
```

If the diagnostic reports permission denied in a Windows PATH directory, retry with Windows paths temporarily removed:

```bash
PATH="$(echo "$PATH" | tr ':' '\n' | grep -v '^/mnt/c/' | paste -sd: -)" nix config check
```

A message saying you are not trusted by the Nix daemon is informational; there's no need to grant additional privileges. Native Linux users can use the corresponding [LibreLane installation guide](https://librelane.readthedocs.io/en/latest/installation/index.html).

### 3. Start the development environment

Once the preview branch is available, clone it:

```bash
mkdir -p ~/UVASIC
cd ~/UVASIC
git clone -b feat/8-toolchain-preview https://github.com/UVASIC/eda-infrastructure.git
cd eda-infrastructure
nix develop .#rtl
```

If the branch has been merged, use the agreed release commit or tag instead. Do not regenerate `flake.lock`.

We have two environments:

| Command | What it's for |
|---|---|
| `nix develop` or `nix develop .#rtl` | RTL, simulation, verification and onboarding |
| `nix develop .#asic` | RTL tools plus synthesis, place and route, and physical verification |

The first launch may take a while as Nix downloads the tools. Subsequent launches use cached packages. Type `exit` to leave a Nix shell before switching to another one. You can edit your own project checkout and run the EDA tools from there after entering the shell. We will integrate the shared flake into project repositories later.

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
