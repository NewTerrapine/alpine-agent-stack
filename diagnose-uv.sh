#!/bin/sh
# Alpine uv "Illegal instruction" diagnostic script
# Run with: sh diagnose-uv.sh   (or chmod +x and ./diagnose-uv.sh)

echo "=============================================="
echo "  Alpine / uv Illegal Instruction Diagnostic"
echo "=============================================="
echo ""

echo "=== 1. System & Architecture ==="
echo "uname -a:"
uname -a
echo ""
echo "uname -m: $(uname -m)"
echo "uname -p: $(uname -p 2>/dev/null || echo 'n/a')"
echo "getconf LONG_BIT: $(getconf LONG_BIT 2>/dev/null || echo 'n/a')"
echo ""

echo "=== 2. CPU Information ==="
if [ -f /proc/cpuinfo ]; then
    echo "First 40 lines of /proc/cpuinfo:"
    head -40 /proc/cpuinfo
    echo ""
    echo "CPU flags / Features line(s):"
    grep -E 'flags|Features|model name|Hardware|Revision' /proc/cpuinfo | head -10
else
    echo "/proc/cpuinfo not found"
fi
echo ""

echo "=== 3. PATH and uv location ==="
echo "PATH=$PATH"
echo ""
echo "which uv: $(which uv 2>/dev/null || echo 'NOT FOUND')"
echo "which uvx: $(which uvx 2>/dev/null || echo 'NOT FOUND')"
echo ""
echo "Contents of ~/.local/bin (if exists):"
ls -la "$HOME/.local/bin/" 2>/dev/null || echo "  (directory does not exist)"
echo ""

echo "=== 4. File type of uv binary ==="
UV_BIN=$(which uv 2>/dev/null)
if [ -n "$UV_BIN" ] && [ -f "$UV_BIN" ]; then
    echo "Binary: $UV_BIN"
    echo "Size: $(ls -l "$UV_BIN" | awk '{print $5}') bytes"
    echo ""
    if command -v file >/dev/null 2>&1; then
        file "$UV_BIN"
    else
        echo "'file' command not available — installing temporarily..."
        apk add --no-cache file >/dev/null 2>&1 && file "$UV_BIN" || echo "Could not install 'file'"
    fi
    echo ""
    echo "ldd output (shared library deps):"
    ldd "$UV_BIN" 2>&1 || echo "  (static binary or ldd failed)"
    echo ""
    echo "First 16 bytes (hex) of the binary:"
    head -c 16 "$UV_BIN" | od -An -tx1 2>/dev/null || xxd -l 16 "$UV_BIN" 2>/dev/null || echo "  (od/xxd not available)"
else
    echo "uv binary not found in PATH"
fi
echo ""

echo "=== 5. Attempt to run uv ==="
echo "Running: uv --version"
uv --version 2>&1
echo "Exit code: $?"
echo ""

echo "=== 6. Check for other uv copies ==="
echo "Searching common locations..."
find /usr /opt /home /root -name "uv" -type f 2>/dev/null | head -20
echo ""

echo "=== 7. Alpine / musl info ==="
echo "Alpine release:"
cat /etc/alpine-release 2>/dev/null || echo "  (not found)"
echo ""
echo "musl version:"
ldd --version 2>&1 | head -3
echo ""

echo "=== 8. Available uv release assets (optional) ==="
echo "Checking if the i686 musl binary exists on GitHub..."
curl -sI "https://github.com/astral-sh/uv/releases/latest/download/uv-i686-unknown-linux-musl.tar.gz" | head -5
echo ""

echo "=============================================="
echo "  Diagnostic complete"
echo "=============================================="
echo ""
echo "Please copy the entire output above and paste it back."
