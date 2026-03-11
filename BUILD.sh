#!/bin/bash
# ================================================================
# ANON-IRAN OS v7.0 — ISO Build Script
# Tested on: Debian 12 Bookworm / Ubuntu 22.04+
# Requires: live-build, debootstrap, xorriso, squashfs-tools
# Build time: ~2-4 hours depending on internet speed
# Output: ANON-IRAN-OS-v7.0-amd64.hybrid.iso (~6-8GB)
# ================================================================
set -e
RED='\033[0;31m'; BRED='\033[1;31m'; CYAN='\033[0;36m'; NC='\033[0m'

echo -e "${BRED}"
cat << 'BANNER'
 █████╗ ███╗   ██╗ ██████╗ ███╗   ██╗      ██╗ ██████╗ ███████╗
██╔══██╗████╗  ██║██╔═══██╗████╗  ██║     ██╔╝██╔═══██╗██╔════╝
███████║██╔██╗ ██║██║   ██║██╔██╗ ██║    ██╔╝ ██║   ██║███████╗
██╔══██║██║╚██╗██║██║   ██║██║╚██╗██║   ██╔╝  ██║   ██║╚════██║
██║  ██║██║ ╚████║╚██████╔╝██║ ╚████║  ██╔╝   ╚██████╔╝███████║
╚═╝  ╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚═╝  ╚═══╝ ╚═╝     ╚═════╝ ╚══════╝
BANNER
echo -e "${CYAN}  v7.0 ISO Build System — Red Team Security Platform${NC}"
echo ""

# Check root
[ "$EUID" -ne 0 ] && { echo -e "${RED}[!] Run as root: sudo ./BUILD.sh${NC}"; exit 1; }

# Check we're in the right dir
[ ! -f "auto/config" ] && { echo -e "${RED}[!] Run from ANON-IRAN-ISO directory${NC}"; exit 1; }

echo -e "${CYAN}[*] Installing build dependencies...${NC}"
apt-get update -qq
apt-get install -y --no-install-recommends \
  live-build \
  debootstrap \
  xorriso \
  squashfs-tools \
  grub-pc-bin \
  grub-efi-amd64-bin \
  mtools \
  syslinux \
  isolinux \
  rsync \
  git \
  curl \
  wget \
  ca-certificates \
  gnupg

echo -e "${CYAN}[*] Cleaning previous build...${NC}"
lb clean --purge 2>/dev/null || true

echo -e "${CYAN}[*] Configuring build...${NC}"
chmod +x auto/config auto/build auto/clean
chmod +x config/hooks/normal/*.hook.chroot 2>/dev/null || true
chmod +x config/hooks/live/*.hook.live 2>/dev/null || true
./auto/config

echo -e "${CYAN}[*] Starting ISO build (this takes 2-4 hours)...${NC}"
echo -e "${RED}    DO NOT INTERRUPT${NC}"
echo ""

START=$(date +%s)
lb build 2>&1 | tee build.log

END=$(date +%s)
ELAPSED=$(( END - START ))

if ls *.iso 2>/dev/null | head -1; then
  ISO=$(ls *.iso | head -1)
  SIZE=$(du -sh "$ISO" | awk '{print $1}')
  echo ""
  echo -e "${BRED}╔══════════════════════════════════════════╗"
  echo -e "║     BUILD COMPLETE — ANON-IRAN OS v7.0   ║"
  echo -e "╚══════════════════════════════════════════╝${NC}"
  echo -e "  ${CYAN}ISO:${NC}     $ISO"
  echo -e "  ${CYAN}Size:${NC}    $SIZE"
  echo -e "  ${CYAN}Time:${NC}    ${ELAPSED}s ($(( ELAPSED/60 )) min)"
  echo ""
  echo -e "  ${CYAN}Write to USB:${NC}"
  echo -e "  ${RED}sudo dd if=$ISO of=/dev/sdX bs=4M status=progress oflag=sync${NC}"
  echo ""
  echo -e "  ${CYAN}Test in VirtualBox/QEMU:${NC}"
  echo -e "  ${RED}qemu-system-x86_64 -m 4096 -cdrom $ISO -boot d${NC}"
else
  echo -e "${RED}[!] Build failed — check build.log${NC}"
  exit 1
fi
