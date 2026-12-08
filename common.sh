#!/data/data/com.termux/files/usr/bin/bash
MOON_DIR="${HOME}/.config/moonvps"
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
BLUE='\033[0;34m'; MAGENTA='\033[0;35m'; CYAN='\033[0;36m'
WHITE='\033[1;37m'; DIM='\033[0;90m'; RESET='\033[0m'

banner() {
  echo -e "${MAGENTA}"
  cat <<'ART'
 __  __  ___   ___  _   _ _   _ ____  ____  
|  \/  |/ _ \ / _ \| \ | | \ | |  _ \/ ___| 
| |\/| | | | | | | |  \| |  \| | |_) \___ \ 
| |  | | |_| | |_| | |\  | |\  |  __/ ___) |
|_|  |_|\___/ \___/|_| \_|_| \_|_|   |____/ 
             MAKER #1
ART
  echo -e "${RESET}${DIM}                 CREDITS: N1GHTU${RESET}"
}
pause() { echo; read -rp "Press Enter to continue..." _; }
ok() { echo -e "${GREEN}[OK]${RESET} $*"; }
warn() { echo -e "${YELLOW}[!]${RESET} $*"; }
fail() { echo -e "${RED}[ERROR]${RESET} $*"; }
has_cmd() { command -v "$1" >/dev/null 2>&1; }

device_dashboard() {
  clear
  banner
  echo -e "${WHITE}DEVICE DASHBOARD${RESET}"
  echo "Android/Kernel: $(uname -sr 2>/dev/null || echo unknown)"
  echo "Architecture:   $(uname -m 2>/dev/null || echo unknown)"
  echo "Shell:          ${SHELL:-unknown}"
  if [[ "$(id -u)" == "0" ]]; then
    echo -e "Privileges:     ${GREEN}Root detected${RESET}"
  else
    echo -e "Privileges:     ${YELLOW}Normal user (no root)${RESET}"
  fi
  if has_cmd free; then free -h; else echo "Memory: use Android Settings for device-wide RAM."; fi
  if has_cmd df; then
    echo
    echo "Storage:"
    df -h "$HOME" 2>/dev/null | head -n 2
  fi
  echo
  echo "Battery details (if Termux:API is installed):"
  if has_cmd termux-battery-status; then termux-battery-status 2>/dev/null || true
  else echo "Install Termux:API app + package to view battery details."; fi
}

backup_config() {
  local stamp out
  stamp="$(date +%Y%m%d-%H%M%S)"
  out="$MOON_DIR/backups/moonvps-config-$stamp.tar.gz"
  tar -czf "$out" -C "$MOON_DIR" profiles
  chmod 600 "$out"
  ok "Backup created: $out"
  pause
}

uptime_info() {
  clear
  banner
  echo -e "${WHITE}24/7 INFORMATION${RESET}"
  echo "Local Android/Termux is not a guaranteed 24/7 host."
  echo "Android can stop apps because of battery, memory, heat, or reboot."
  echo
  echo "Optional command to reduce sleep interruptions:"
  echo "  termux-wake-lock"
  echo "Release it with:"
  echo "  termux-wake-unlock"
  echo
  echo "For reliable always-on hosting, use a cloud VPS and run services"
  echo "under systemd (where supported by your provider's Linux image)."
}
