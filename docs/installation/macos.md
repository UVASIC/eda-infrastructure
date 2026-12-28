
## Getting started (macOS)

macOS users can use Docker to run the existing x86-64 Linux toolchain in an isolated environment. This allows us to reuse the same Nix configuration and pinned dependencies without maintaining a separate macOS toolchain.

On Apple Silicon (M-series Macs), Docker runs the x86-64 environment through emulation, which may result in reduced performance. Native ARM64 and macOS support will be evaluated in future releases.

We use XQuartz to display graphical EDA applications running inside the container. All EDA tools remain managed by Nix to maintain consistency across development environments.

This installation method is experimental and pending validation.

### 1. Set up Docker

Download and install [Docker Desktop for Mac](https://docs.docker.com/desktop/setup/install/mac-install/). Select the appropriate installer for your processor (Apple Silicon or Intel).

Open Docker Desktop and ensure the Docker engine is running. In Terminal, verify the installation:

```bash
docker --version
docker run --rm hello-world
docker run --rm --platform linux/amd64 ubuntu:24.04 uname -m
```

The last command should print `x86_64`.

### 2. Set up XQuartz

Download and install [XQuartz](https://www.xquartz.org/), or install it using Homebrew:

```bash
brew install --cask xquartz
```

Log out and back into macOS after installation.

Open XQuartz:

```bash
open -a XQuartz
```

Navigate to **XQuartz → Settings → Security** and enable:

- Authenticate connections
- Allow connections from network clients

Quit and reopen XQuartz for the changes to take effect.

XQuartz provides the X11 display server used by graphical Linux applications. It does not install or manage any EDA dependencies.

### 3. Clone the infrastructure repository

In your macOS terminal, run:

```bash
mkdir -p ~/UVASIC
cd ~/UVASIC
git clone -b feat/8-toolchain-preview https://github.com/UVASIC/eda-infrastructure.git
cd eda-infrastructure
```

If the branch has been merged, use the agreed release commit or tag instead. Do not regenerate `flake.lock`.

Keep UVASIC project repositories under `~/UVASIC` so they can be accessed from within the container.

### 4. Configure graphical authentication

With XQuartz running, create a dedicated X11 authentication file for the container:

```bash
mkdir -p ~/.uvasic
touch ~/.uvasic/xauthority
chmod 600 ~/.uvasic/xauthority

/opt/X11/bin/xauth nlist "$DISPLAY" \
    | sed 's/^..../ffff/' \
    | /opt/X11/bin/xauth -f ~/.uvasic/xauthority nmerge -
```

Verify that the authentication file contains an entry:

```bash
/opt/X11/bin/xauth -f ~/.uvasic/xauthority list
```

If no entries appear, verify that XQuartz is running and that your `DISPLAY` environment variable is set:

```bash
echo "$DISPLAY"
```

You may need to close and reopen your macOS terminal.

Do not commit the authentication file or disable X11 access control using `xhost +`.

### 5. Set up the Nix container

Launch an x86-64 Linux container with Nix installed:

```bash
docker run -it \
    --name uvasic-eda \
    --platform linux/amd64 \
    -e DISPLAY=host.docker.internal:0 \
    -e XAUTHORITY=/tmp/.Xauthority \
    -e QT_X11_NO_MITSHM=1 \
    -v "$HOME/.uvasic:/run/uvasic:ro" \
    -v "$HOME/UVASIC:/workspace" \
    -w /workspace/eda-infrastructure \
    nixos/nix:2.35.4 \
    bash
```

Inside the container, create a symbolic link to the X11 authentication file:

```bash
ln -sf /run/uvasic/xauthority /tmp/.Xauthority
```

The container mounts your local `~/UVASIC` directory at `/workspace`. Changes made to project files inside the container will be reflected on your Mac, and vice versa.

Configure Nix inside the container:

```bash
mkdir -p /etc/nix

cat >> /etc/nix/nix.conf <<'EOF'
experimental-features = nix-command flakes
extra-substituters = https://nix-cache.fossi-foundation.org
extra-trusted-public-keys = nix-cache.fossi-foundation.org:3+K59iFwXqKsL7BNu6Guy0v+uTlwsxYQxjspXzqLYQs=
EOF
```

This configures Nix and the binary cache used for LibreLane's EDA dependencies. Nix does not need to be installed on macOS itself.

Verify the environment:

```bash
uname -m
nix --version
nix config check
echo "$DISPLAY"
```

The architecture should report `x86_64`, and the display should report `host.docker.internal:0`.

### 6. Start the development environment

From the infrastructure repository inside the container, run:

```bash
nix develop .#rtl
```

We have two environments:

| Command | What it's for |
|---|---|
| `nix develop` or `nix develop .#rtl` | RTL, simulation, verification and onboarding |
| `nix develop .#asic` | RTL tools plus synthesis, place and route, and physical verification |

The first launch may take a while as Nix downloads the tools. Subsequent launches reuse packages stored in the container.

Proceed to the **Running the smoke tests** section to validate the environment.

### 7. Verify graphical applications

Within the appropriate Nix development shell, launch GTKWave:

```bash
gtkwave
```

Exit the RTL shell and enter the ASIC shell:

```bash
exit
cd /workspace/eda-infrastructure
nix develop .#asic
```

Launch KLayout:

```bash
klayout
```

Both applications should open graphical windows on your macOS desktop through XQuartz, while continuing to execute inside the container.

After completing the physical design smoke test, open the generated GDSII file using the KLayout command provided in the smoke-test instructions.

All graphical EDA applications should be launched from the pinned Nix environment rather than installed independently on macOS.

### 8. Subsequent development sessions

Start Docker Desktop and XQuartz:

```bash
open -a Docker
open -a XQuartz
```

Refresh the X11 authentication file from your macOS terminal:

```bash
/opt/X11/bin/xauth nlist "$DISPLAY" \
    | sed 's/^..../ffff/' \
    | /opt/X11/bin/xauth -f ~/.uvasic/xauthority nmerge -
```

Reconnect to the existing container:

```bash
docker start -ai uvasic-eda
```

Enter the desired development environment:

```bash
cd /workspace/eda-infrastructure
nix develop .#rtl
```

You can edit source files directly on macOS using your preferred editor. Compilation, simulation, verification, physical implementation and graphical EDA applications should be executed inside the container.

To leave the Nix shell, run `exit`. Run `exit` again to stop the container.

Do not remove the container unless necessary, as doing so will remove its installed Nix packages, configuration and locally cached PDKs. Your project repositories will remain on your Mac.

### Troubleshooting

If a graphical application fails to launch:

- Ensure Docker Desktop and XQuartz are running.
- Verify that network client connections are enabled in XQuartz.
- Verify that `DISPLAY` is set to `host.docker.internal:0` inside the container.
- Refresh the X11 authentication file if XQuartz has been restarted.
- Ensure the application is available in the selected Nix development shell.

If problems persist, report them in the issue tracker rather than independently installing different EDA tool versions.

### macOS limitations

- The Docker-based environment has not yet completed our smoke-test validation.
- Apple Silicon users may experience reduced performance due to x86-64 emulation.
- Docker requires additional memory and disk space compared to native installations.
- XQuartz forwarding and graphical application compatibility are pending validation.
- Native ARM64 Linux and macOS Nix environments remain under evaluation.

Report installation and toolchain issues under [standardized EDA environment (#8)](https://github.com/UVASIC/eda-infrastructure/issues/8).
