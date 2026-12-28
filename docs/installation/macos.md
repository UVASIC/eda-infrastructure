
# Getting started (macOS)

[Back to README](../../README.md)

The toolchain was initially validated on Apple Silicon on December 28, 2026, using Docker, Nix and XQuartz. Docker runs the existing x86-64 Linux environment through emulation, while XQuartz displays graphical applications.

All EDA tools remain managed by Nix. Native macOS and ARM64 support are still under evaluation.

## 1. Install Docker and XQuartz

Download and install [Docker Desktop](https://docs.docker.com/desktop/setup/install/mac-install/) and [XQuartz](https://www.xquartz.org/).

Alternatively, if you have Homebrew:

```bash
brew install --cask docker xquartz
```

Log out and back into macOS after installing XQuartz.

Start both applications:

```bash
open -a Docker
open -a XQuartz
```

Under **XQuartz → Settings → Security**, enable:

- Authenticate connections
- Allow connections from network clients

Restart XQuartz after changing these settings.

## 2. Configure XQuartz authentication

From your regular macOS terminal, run:

```bash
mkdir -p ~/.uvasic
touch ~/.uvasic/xauthority
chmod 600 ~/.uvasic/xauthority

/opt/X11/bin/xauth nlist :0 \
    | sed 's/^..../ffff/' \
    | /opt/X11/bin/xauth -f ~/.uvasic/xauthority nmerge -
```

Keep XQuartz running whenever using graphical EDA applications. Do not share the authentication file or disable X11 access control.

## 3. Clone the infrastructure repository

Keep UVASIC repositories in your local home directory rather than on your Desktop or in an iCloud-synchronized folder.

```bash
mkdir -p ~/UVASIC
cd ~/UVASIC
git clone -b feat/8-toolchain-preview https://github.com/UVASIC/eda-infrastructure.git
cd eda-infrastructure
```

If the branch has been merged, use the agreed release commit or tag instead. If you already have a checkout, use the existing repository.

Verify that `flake.nix` and `flake.lock` exist. Do not regenerate the lock file.

## 4. Create and configure the container

From your macOS terminal:

```bash
docker run -it \
    --name uvasic-eda \
    --platform linux/amd64 \
    -e DISPLAY=host.docker.internal:0 \
    -e XAUTHORITY=/run/uvasic/xauthority \
    -e QT_X11_NO_MITSHM=1 \
    -v "$HOME/.uvasic:/run/uvasic:ro" \
    -v "$HOME/UVASIC:/workspace" \
    -w /workspace/eda-infrastructure \
    nixos/nix:2.35.4 \
    bash
```

Inside the container, configure Nix:

```bash
cat >> /etc/nix/nix.conf <<'EOF'
experimental-features = nix-command flakes
extra-substituters = https://nix-cache.fossi-foundation.org
extra-trusted-public-keys = nix-cache.fossi-foundation.org:3+K59iFwXqKsL7BNu6Guy0v+uTlwsxYQxjspXzqLYQs=
filter-syscalls = false
EOF
```

The `filter-syscalls` setting works around a seccomp compatibility issue under x86-64 emulation. It disables one layer of Nix build security and should only be used within this container.

Your local `~/UVASIC` directory is accessible inside Docker at `/workspace`.

## 5. Start the development environment

Inside the container:

```bash
nix develop .#rtl
```

We provide two environments:

| Command | What it's for |
|---|---|
| `nix develop .#rtl` | RTL, simulation and verification |
| `nix develop .#asic` | RTL tools plus physical implementation |

The first launch may take a while as Nix downloads the tools. Subsequent launches reuse cached packages.

Complete the [smoke tests](../smoke-tests.md) before beginning development.

## Subsequent development sessions

Start Docker and XQuartz. Refresh X11 authentication after restarting XQuartz:

```bash
open -a Docker
open -a XQuartz

/opt/X11/bin/xauth nlist :0 \
    | sed 's/^..../ffff/' \
    | /opt/X11/bin/xauth -f ~/.uvasic/xauthority nmerge -
```

Once both applications are running, enter the existing container:

```bash
docker start -ai uvasic-eda
```

Then enter your desired Nix environment:

```bash
cd /workspace/eda-infrastructure
nix develop .#rtl
```

Edit source files using your preferred macOS editor and execute EDA tools inside Docker.

Type `exit` to leave the Nix shell and again to stop the container. Do not recreate the container each session; its dependencies and configuration are preserved.

## Troubleshooting

### Graphical applications fail to open

Ensure XQuartz is running and refresh authentication. Verify that XQuartz is listening:

```bash
lsof -nP -iTCP:6000 -sTCP:LISTEN
```

### Fontconfig errors

Inside the Nix shell, locate and temporarily configure an available Fontconfig configuration:

```bash
fc_config="$(find /nix/store \
    -path '*/etc/fonts/fonts.conf' 2>/dev/null | head -n 1)"

if [ -n "$fc_config" ]; then
    export FONTCONFIG_FILE="$fc_config"
    export FONTCONFIG_PATH="$(dirname "$fc_config")"
fi
```

This is a temporary workaround. Standardized Fontconfig initialization is still pending.

### Repository appears empty inside Docker

Ensure your repository is located at `~/UVASIC/eda-infrastructure` on macOS and contains `flake.nix` and `flake.lock`.

Report other issues under [standardized EDA environment (#8)](https://github.com/UVASIC/eda-infrastructure/issues/8) rather than independently modifying pinned dependencies.
