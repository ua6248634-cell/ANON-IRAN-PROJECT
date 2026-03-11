#!/bin/sh
# ================================================================
# ANON-IRAN OS v7.0 — STARTER SCRIPT
# Works even when BUILD.sh has no execute bit
# Run with:  sh START.sh
# ================================================================

echo "================================================="
echo "  ANON-IRAN OS v7.0 — Build Starter"
echo "================================================="

# Fix ALL script permissions first
echo "[*] Fixing execute permissions..."
chmod +x BUILD.sh          2>/dev/null || true
chmod +x WRITE-USB.sh      2>/dev/null || true
chmod +x auto/build        2>/dev/null || true
chmod +x auto/clean        2>/dev/null || true
chmod +x auto/config       2>/dev/null || true
find config/hooks -name "*.chroot" -exec chmod +x {} \; 2>/dev/null || true
find config/hooks -name "*.live"   -exec chmod +x {} \; 2>/dev/null || true
echo "[✓] All permissions fixed"

# Check root
if [ "$(id -u)" -ne 0 ]; then
  echo ""
  echo "[!] Root required. Re-running with sudo..."
  exec sudo sh "$0" "$@"
fi

# Check dependencies
echo "[*] Checking dependencies..."
MISSING=""
for dep in live-build debootstrap xorriso squashfs-tools curl git; do
  command -v $dep >/dev/null 2>&1 || MISSING="$MISSING $dep"
done

if [ -n "$MISSING" ]; then
  echo "[*] Installing missing:$MISSING"
  apt-get update -qq
  apt-get install -y $MISSING
fi

echo "[✓] All dependencies OK"
echo ""
echo "[*] Starting build..."
exec ./BUILD.sh
