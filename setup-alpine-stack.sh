#!/bin/sh
# Setup Script for Alpine Linux (BusyBox ash / sh compliant)
# Architecture-aware: supports x86_64, aarch64, and i686
# Installs uv (musl binary), system build dependencies, and modular AI agent stack.

set -e

echo "=== [1/5] Detecting architecture and updating Alpine packages ==="
ARCH=$(uname -m)
case "$ARCH" in
    x86_64|amd64)
        UV_ARCH="x86_64-unknown-linux-musl"
        ;;
    aarch64|arm64)
        UV_ARCH="aarch64-unknown-linux-musl"
        ;;
    i686|i386|x86)
        UV_ARCH="i686-unknown-linux-musl"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        echo "This script currently supports x86_64, aarch64, and i686."
        exit 1
        ;;
esac
echo "Detected architecture: $ARCH → uv target $UV_ARCH"

apk update
apk add --no-cache \
    curl \
    git \
    ffmpeg \
    python3 \
    py3-pip \
    build-base \
    libffi-dev \
    openssl-dev \
    ca-certificates

echo "=== [2/5] Installing uv (official musl binary for $UV_ARCH) ==="
# Prefer direct GitHub release binary to avoid installer architecture detection issues on Alpine
TMPDIR=$(mktemp -d)
cd "$TMPDIR"

RELEASE_URL="https://github.com/astral-sh/uv/releases/latest/download/uv-${UV_ARCH}.tar.gz"

echo "Downloading: $RELEASE_URL"
if ! curl -LsSf -o uv.tar.gz "$RELEASE_URL"; then
    echo "Direct download failed, falling back to official installer..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
else
    tar -xzf uv.tar.gz
    # The tarball may contain the binaries directly or inside a directory
    if [ -f uv ]; then
        mkdir -p "$HOME/.local/bin"
        mv uv uvx "$HOME/.local/bin/" 2>/dev/null || mv uv "$HOME/.local/bin/"
    elif [ -d uv-* ]; then
        mkdir -p "$HOME/.local/bin"
        mv uv-*/uv uv-*/uvx "$HOME/.local/bin/" 2>/dev/null || true
    else
        # Some releases put binaries in the root of the extracted archive
        find . -name "uv" -type f -exec mv {} "$HOME/.local/bin/" \;
        find . -name "uvx" -type f -exec mv {} "$HOME/.local/bin/" \;
    fi
fi

# Ensure PATH
export PATH="$HOME/.local/bin:$PATH"
if [ -f "$HOME/.profile" ]; then
    grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.profile" 2>/dev/null || \
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
fi

cd - >/dev/null
rm -rf "$TMPDIR"

echo "=== [3/5] Verifying uv Installation ==="
if ! command -v uv >/dev/null 2>&1; then
    echo "ERROR: uv not found in PATH after installation"
    echo "PATH is currently: $PATH"
    ls -la "$HOME/.local/bin/" 2>/dev/null || true
    exit 1
fi
uv --version

echo "=== [4/5] Installing Modular Agent Tools via uv tool ==="
export UV_LINK_MODE=copy

# Install CrewAI
uv tool install crewai || echo "Warning: crewai install had issues (may already be present)"

# Open WebUI (prefer uvx later if tool install fails)
uv tool install open-webui --python 3.12 2>/dev/null || \
    echo "Open WebUI will be launched via 'uvx --python 3.12 open-webui@latest' when needed"

echo "=== [5/5] Environment Verification Complete ==="
echo "Installed tools summary:"
uv tool list 2>/dev/null || true

echo ""
echo "Setup finished successfully on $ARCH!"
echo ""
echo "To run Open WebUI as a lightweight service:"
echo "  DATA_DIR=~/.open-webui uvx --python 3.12 open-webui@latest serve"
echo ""
echo "To test the agent runner:"
echo "  python3 alpine_crew_runner.py"
