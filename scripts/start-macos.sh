#!/usr/bin/env bash

set -euo pipefail

CONTAINER_NAME="uvasic-eda"
XAUTH_FILE="$HOME/.uvasic/xauthority"

# Verify Docker is running
if ! docker info >/dev/null 2>&1; then
    echo "Please start Docker Desktop first."
    exit 1
fi

# Start XQuartz if necessary
open -a XQuartz

# Verify XQuartz is ready
if ! lsof -nP -iTCP:6000 -sTCP:LISTEN >/dev/null; then
    echo "XQuartz is not ready. Ensure network connections are enabled."
    exit 1
fi

# Refresh X11 authentication
/opt/X11/bin/xauth nlist :0 \
    | sed 's/^..../ffff/' \
    | /opt/X11/bin/xauth -f "$XAUTH_FILE" nmerge -

# Verify container exists
if ! docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    echo "UVASIC container not found. Run the initial setup first."
    exit 1
fi

# Enter container
if [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER_NAME")" = "true" ]; then
    docker exec -it "$CONTAINER_NAME" bash
else
    docker start -ai "$CONTAINER_NAME"
fi