#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

if [[ -z "${PREFIX:-}" || "${PREFIX}" != *com.termux* ]]; then
  echo "Run this installer inside Termux."
  exit 1
fi

echo "🌙 Installing MoonVPS Maker #1 dependencies..."
pkg update -y
pkg install -y bash coreutils procps termux-api openssh curl git
pkg install -y proot-distro || true

mkdir -p "$HOME/.config/moonvps/profiles" "$HOME/.config/moonvps/backups"
chmod 700 "$HOME/.config/moonvps" "$HOME/.config/moonvps/profiles" "$HOME/.config/moonvps/backups"

chmod +x ./moonvps ./lib/*.sh
echo
echo "Installation complete."
echo "Start with: ./moonvps"
echo "Optional uptime helper: termux-wake-lock (does not guarantee 24/7 uptime)."
