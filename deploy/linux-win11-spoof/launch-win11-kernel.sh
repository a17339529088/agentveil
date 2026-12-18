#!/usr/bin/env bash
set -euo pipefail

# AgentVeil v2.4.3 — Launch Standalone Linux Chromium Kernel in Verified Win11 Spoof Mode
# Usage:
#   bash launch-win11-kernel.sh [--base-dir /opt/agentveil] [--port 9222] [--seed 55993] \
#     [--timezone America/Los_Angeles] [--win-size 1920,1080] [--proxy http://127.0.0.1:7897] \
#     [--profile-dir /tmp/av_win11_profile] [--url about:blank]

BASE_DIR="/opt/agentveil"
PORT="9222"
SEED="55993"
TIMEZONE="America/Los_Angeles"
WIN_SIZE="1920,1080"
PROXY=""
PROFILE_DIR="/tmp/av_win11_profile"
URL="about:blank"
GPU_VENDOR="Google Inc. (NVIDIA)"
GPU_RENDERER="ANGLE (NVIDIA, NVIDIA GeForce RTX 3080 Laptop GPU (0x000024DC) Direct3D11 vs_5_0 ps_5_0, D3D11)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base-dir) BASE_DIR="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    --seed) SEED="$2"; shift 2 ;;
    --timezone) TIMEZONE="$2"; shift 2 ;;
    --win-size) WIN_SIZE="$2"; shift 2 ;;
    --proxy) PROXY="$2"; shift 2 ;;
    --profile-dir) PROFILE_DIR="$2"; shift 2 ;;
    --url) URL="$2"; shift 2 ;;
    --gpu-vendor) GPU_VENDOR="$2"; shift 2 ;;
    --gpu-renderer) GPU_RENDERER="$2"; shift 2 ;;
    -h|--help)
      sed -n '3,10p' "$0"
      exit 0
      ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

CHROME="$BASE_DIR/browser/chrome"
FC_CONF="$BASE_DIR/data/win11-fonts.conf"

if [[ ! -x "$CHROME" ]]; then
  echo "FATAL: Chromium kernel not found or not executable at $CHROME"
  exit 1
fi

if ! pgrep -f '[X]vfb :99' >/dev/null 2>&1; then
  nohup Xvfb :99 -screen 0 1920x1080x24 -ac -nolisten tcp >/tmp/av_xvfb.log 2>&1 </dev/null &
  sleep 1
fi

mkdir -p "$PROFILE_DIR"

export DISPLAY="${DISPLAY:-:99}"
export TZ="$TIMEZONE"
if [[ -f "$FC_CONF" ]]; then
  export FONTCONFIG_FILE="$FC_CONF"
fi

ARGS=(
  "--user-data-dir=$PROFILE_DIR"
  "--remote-debugging-port=$PORT"
  "--remote-allow-origins=*"
  "--no-first-run"
  "--no-default-browser-check"
  "--no-sandbox"
  "--disable-dev-shm-usage"
  "--use-gl=angle"
  "--use-angle=swiftshader"
  "--enable-unsafe-swiftshader"
  "--ignore-gpu-blocklist"
  "--use-webgpu-adapter=swiftshader"
  "--enable-unsafe-webgpu"
  "--disable-accelerated-2d-canvas"
  "--enable-features=Vulkan"
  "--use-fake-device-for-media-stream"
  "--device-seed=$SEED"
  "--disable-spoofing=canvas,clientrects,audio"
  "--device-platform=windows"
  "--device-gpu-spoof-mode=free"
  "--device-gpu-vendor=$GPU_VENDOR"
  "--device-gpu-renderer=$GPU_RENDERER"
  "--timezone=$TIMEZONE"
  "--window-size=$WIN_SIZE"
  "--force-webrtc-ip-handling-policy=disable_non_proxied_udp"
)

if [[ -n "$PROXY" ]]; then
  ARGS+=("--proxy-server=$PROXY")
fi

ARGS+=("$URL")

echo "Launching AgentVeil v2.4.3 Win11-spoofed Chromium on CDP port $PORT (DISPLAY=$DISPLAY, FONTCONFIG_FILE=${FONTCONFIG_FILE:-<system>})..."
exec "$CHROME" "${ARGS[@]}"
