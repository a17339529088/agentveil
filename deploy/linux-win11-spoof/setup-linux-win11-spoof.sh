#!/usr/bin/env bash
set -euo pipefail

# AgentVeil — Linux -> Windows 11 Spoof Kit One-Click Setup (Version-Independent)
# Usage:
#   bash setup-linux-win11-spoof.sh [--base-dir /opt/agentveil] [--install-binaries] [--version v2.5.0] [--skip-apt]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="/opt/agentveil"
INSTALL_BINARIES=0
SKIP_APT=0
RELEASE_TAG="latest"
FALLBACK_TAG="v2.5.0"
REPO="a17339529088/agentveil"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base-dir) BASE_DIR="$2"; shift 2 ;;
    --install-binaries) INSTALL_BINARIES=1; shift ;;
    --version) RELEASE_TAG="$2"; shift 2 ;;
    --skip-apt) SKIP_APT=1; shift ;;
    -h|--help)
      echo "Usage: bash $0 [--base-dir /opt/agentveil] [--install-binaries] [--version latest|v2.5.0] [--skip-apt]"
      exit 0
      ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

DATA_DIR="$BASE_DIR/data"
FONTS_DST="$DATA_DIR/fonts/win"
FC_CACHE="$DATA_DIR/fc-cache"
FC_CONF="$DATA_DIR/win11-fonts.conf"

echo "=== [1/4] Preparing directories in $BASE_DIR ==="
mkdir -p "$BASE_DIR/browser" "$FONTS_DST" "$FC_CACHE"

if [[ "$SKIP_APT" -eq 0 ]] && command -v apt-get >/dev/null 2>&1 && [[ "$(id -u)" -eq 0 ]]; then
  echo "=== [2/4] Installing Xvfb, fontconfig & Chromium runtime dependencies ==="
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq \
    xvfb fontconfig curl ca-certificates tar \
    libnss3 libnspr4 libatk1.0-0 libatk-bridge2.0-0 libcups2 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libpango-1.0-0 libcairo2 libasound2 || \
  apt-get install -y -qq \
    xvfb fontconfig curl ca-certificates tar \
    libnss3 libnspr4 libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 libdrm2 \
    libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 \
    libgbm1 libpango-1.0-0 libcairo2 libasound2t64 || true
else
  echo "=== [2/4] Skipping apt-get (non-root, non-apt, or --skip-apt) ==="
fi

echo "=== [3/4] Installing Win11 core fonts & isolated Fontconfig ==="
if [[ -d "$SCRIPT_DIR/fonts/win" ]]; then
  cp -an "$SCRIPT_DIR/fonts/win/." "$FONTS_DST/" 2>/dev/null || cp -a "$SCRIPT_DIR/fonts/win/." "$FONTS_DST/"
  FONT_COUNT=$(find "$FONTS_DST" -maxdepth 1 -type f | wc -l)
  echo "Installed $FONT_COUNT Windows 11 font files into $FONTS_DST"
else
  echo "[WARN] $SCRIPT_DIR/fonts/win not found! Please place your Win11 fonts into $FONTS_DST"
fi

sed -e "s|__FONTS_DIR__|$FONTS_DST|g" -e "s|__FC_CACHE_DIR__|$FC_CACHE|g" \
  "$SCRIPT_DIR/win11-fonts.conf.template" > "$FC_CONF"

if command -v fc-cache >/dev/null 2>&1; then
  FONTCONFIG_FILE="$FC_CONF" fc-cache -f "$FONTS_DST" || true
  echo "Verified font families (top 10):"
  FONTCONFIG_FILE="$FC_CONF" fc-list : family | sort -u | head -n 10 || true
fi

if [[ -f "$SCRIPT_DIR/launch-win11-kernel.sh" ]]; then
  cp -f "$SCRIPT_DIR/launch-win11-kernel.sh" "$BASE_DIR/launch-win11-kernel.sh"
  chmod +x "$BASE_DIR/launch-win11-kernel.sh"
fi

if [[ "$INSTALL_BINARIES" -eq 1 ]]; then
  if [[ "$RELEASE_TAG" == "latest" ]]; then
    RESOLVED_TAG=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" 2>/dev/null | sed -n 's/.*"tag_name":[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1 || true)
    RELEASE_TAG="${RESOLVED_TAG:-$FALLBACK_TAG}"
  fi
  echo "=== [4/4] Downloading AgentVeil $RELEASE_TAG Linux binaries ==="
  ARCH=$(uname -m)
  if [[ "$ARCH" == "x86_64" ]]; then
    MGR_BIN="CloakBrowserManager-Go-${RELEASE_TAG}-linux-amd64"
    KERNEL_PKG="CloakBrowser-Kernel-Chromium-153.0.8010.27-${RELEASE_TAG}-linux-x64.tar.gz"
  else
    MGR_BIN="CloakBrowserManager-Go-${RELEASE_TAG}-linux-arm64"
    KERNEL_PKG="CloakBrowser-Kernel-Chromium-153.0.8010.27-${RELEASE_TAG}-linux-arm64.tar.gz"
  fi
  BASE_URL="https://github.com/${REPO}/releases/download/${RELEASE_TAG}"
  curl -fL "$BASE_URL/$MGR_BIN" -o "$BASE_DIR/CloakBrowserManager"
  chmod +x "$BASE_DIR/CloakBrowserManager"
  curl -fL "$BASE_URL/$KERNEL_PKG" -o "/tmp/$KERNEL_PKG"
  tar -xzf "/tmp/$KERNEL_PKG" -C "$BASE_DIR/browser"
  rm -f "/tmp/$KERNEL_PKG"
  chmod +x "$BASE_DIR/browser/chrome"
else
  echo "=== [4/4] Binary download skipped (pass --install-binaries to auto-download $RELEASE_TAG) ==="
fi

echo ""
echo "================================================================"
echo "  AgentVeil Linux -> Windows 11 Spoof Setup Complete!"
echo "================================================================"
echo "  Font dir      : $FONTS_DST"
echo "  Fontconfig    : $FC_CONF"
echo "  Kernel script : $BASE_DIR/launch-win11-kernel.sh"
echo ""
echo "  [1] Start Xvfb (if no desktop display):"
echo "      pgrep -f '[X]vfb :99' >/dev/null || nohup Xvfb :99 -screen 0 1920x1080x24 -ac -nolisten tcp >/tmp/xvfb.log 2>&1 &"
echo ""
echo "  [2] Start Manager (then create profile with os=\"windows\"):"
echo "      DISPLAY=:99 FONTCONFIG_FILE=$FC_CONF nohup $BASE_DIR/CloakBrowserManager --no-ui --data-dir $DATA_DIR --listen 0.0.0.0:18817 >/tmp/agentveil.log 2>&1 &"
echo ""
echo "  [3] Or launch standalone Chromium Kernel directly (Playwright/CDP):"
echo "      bash $BASE_DIR/launch-win11-kernel.sh --base-dir $BASE_DIR --port 9222"
echo "================================================================"
