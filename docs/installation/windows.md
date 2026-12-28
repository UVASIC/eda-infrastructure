## Getting started (Windows x86-64)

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