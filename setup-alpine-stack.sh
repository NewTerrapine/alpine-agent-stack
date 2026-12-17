#!/bin/sh
# Setup Script for Alpine Linux (BusyBox ash / sh compliant)
# No uv — uses apk + python3/pip only
# Works on x86_64, aarch64, and i686

set -e

echo "=== [1/4] Updating Alpine packages and installing dependencies ==="
apk update
apk add --no-cache \
    curl \
    git \
    ffmpeg \
    python3 \
    py3-pip \
    py3-virtualenv \
    build-base \
    libffi-dev \
    openssl-dev \
    ca-certificates

echo "=== [2/4] Creating Python virtual environment ==="
# Use a venv so we don't pollute the system Python
VENV_DIR="${HOME}/.alpine-agent-venv"
python3 -m venv "$VENV_DIR"
. "$VENV_DIR/bin/activate"

echo "Python: $(python3 --version)"
echo "pip:    $(pip --version)"

echo "=== [3/4] Installing Python packages ==="
pip install --upgrade pip setuptools wheel

# Core agent stack
pip install \
    crewai \
    pydantic \
    requests

# Open WebUI (optional — can also be run later)
pip install open-webui || echo "Note: open-webui install failed or is heavy; you can install later if needed"

echo "=== [4/4] Environment ready ==="
echo ""
echo "Virtual environment created at: $VENV_DIR"
echo ""
echo "To activate it later:"
echo "  source $VENV_DIR/bin/activate"
echo ""
echo "To run the agent runner:"
echo "  source $VENV_DIR/bin/activate"
echo "  python3 alpine_crew_runner.py"
echo ""
echo "To run Open WebUI (if installed):"
echo "  source $VENV_DIR/bin/activate"
echo "  open-webui serve"
echo "  # or: DATA_DIR=~/.open-webui open-webui serve"
echo ""
echo "Setup finished successfully!"
