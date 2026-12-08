#!/data/data/com.termux/files/usr/bin/bash
PROFILE_DIR="$MOON_DIR/profiles"

cloud_menu() {
  while true; do
    clear; banner
    echo -e "${WHITE}CLOUD SERVERS — SSH${RESET}"
    echo "1) Add SSH profile"
    echo "2) List profiles"
    echo "3) Connect / remote dashboard"
    echo "4) Delete profile"
    echo "0) Back"
    read -rp "Select: " c
    case "$c" in
      1) add_profile ;;
      2) list_profiles; pause ;;
      3) connect_profile ;;
      4) delete_profile ;;
      0) return ;;
      *) warn "Invalid option."; sleep 1 ;;
    esac
  done
}
valid_label() { [[ "$1" =~ ^[a-zA-Z0-9_-]{1,32}$ ]]; }
profile_file() { printf '%s/%s.conf' "$PROFILE_DIR" "$1"; }

add_profile() {
  command -v ssh >/dev/null 2>&1 || { fail "OpenSSH missing. Run ./install.sh."; pause; return; }
  read -rp "Profile label (letters/numbers/_/-): " label
  valid_label "$label" || { fail "Invalid label."; pause; return; }
  [[ ! -e "$(profile_file "$label")" ]] || { fail "That profile already exists."; pause; return; }
  read -rp "Host or IP: " host
  [[ "$host" =~ ^[a-zA-Z0-9._:-]+$ ]] || { fail "Invalid host."; pause; return; }
  read -rp "SSH port [22]: " port
  port="${port:-22}"
  [[ "$port" =~ ^[0-9]{1,5}$ ]] && ((port >= 1 && port <= 65535)) || { fail "Invalid port."; pause; return; }
  read -rp "Linux username: " user
  [[ "$user" =~ ^[a-zA-Z0-9._-]+$ ]] || { fail "Invalid username."; pause; return; }
  read -rp "Private key path [~/.ssh/id_ed25519]: " key
  key="${key:-$HOME/.ssh/id_ed25519}"
  key="${key/#\~/$HOME}"
  [[ -f "$key" ]] || { fail "Key file not found. Create one with ssh-keygen."; pause; return; }
  chmod 600 "$key" 2>/dev/null || true
  {
    printf 'HOST=%q\n' "$host"
    printf 'PORT=%q\n' "$port"
    printf 'USER=%q\n' "$user"
    printf 'KEY=%q\n' "$key"
  } > "$(profile_file "$label")"
  chmod 600 "$(profile_file "$label")"
  ok "Profile '$label' saved. Private key was not copied."
  pause
}
list_profiles() {
  local f
  shopt -s nullglob
  local found=0
  for f in "$PROFILE_DIR"/*.conf; do
    found=1
    echo "- $(basename "$f" .conf)"
  done
  shopt -u nullglob
  ((found)) || echo "No profiles yet."
}
load_profile() {
  local label="$1" f
  valid_label "$label" || return 1
  f="$(profile_file "$label")"
  [[ -f "$f" ]] || return 1
  # Files are created by this program and permission-restricted.
  source "$f"
}
connect_profile() {
  read -rp "Profile label: " label
  load_profile "$label" || { fail "Profile not found."; pause; return; }
  while true; do
    clear; banner
    echo -e "${WHITE}REMOTE: ${label} (${USER}@${HOST}:${PORT})${RESET}"
    echo "1) SSH interactive shell"
    echo "2) System information"
    echo "3) Check common services"
    echo "4) Reboot server (confirmation required)"
    echo "0) Back"
    read -rp "Select: " c
    case "$c" in
      1) ssh -i "$KEY" -p "$PORT" -o IdentitiesOnly=yes "$USER@$HOST" ;;
      2) ssh -i "$KEY" -p "$PORT" -o IdentitiesOnly=yes "$USER@$HOST" 'printf "Host: "; hostname; printf "Uptime: "; uptime; printf "\nMemory:\n"; free -h 2>/dev/null || true; printf "\nDisk:\n"; df -h / 2>/dev/null || true; printf "\nOS:\n"; . /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}"' ;;
      3) ssh -i "$KEY" -p "$PORT" -o IdentitiesOnly=yes "$USER@$HOST" 'for s in ssh nginx apache2 docker; do systemctl is-active "$s" 2>/dev/null | sed "s/^/$s: /" || true; done' ;;
      4)
        warn "Reboot disconnects all users and services."
        read -rp "Type REBOOT to send reboot request: " confirm
        if [[ "$confirm" == "REBOOT" ]]; then
          ssh -t -i "$KEY" -p "$PORT" -o IdentitiesOnly=yes "$USER@$HOST" 'sudo -v && sudo systemctl reboot'
        fi ;;
      0) return ;;
      *) warn "Invalid option."; sleep 1 ;;
    esac
    pause
  done
}
delete_profile() {
  read -rp "Profile label to delete: " label
  valid_label "$label" || { fail "Invalid label."; pause; return; }
  f="$(profile_file "$label")"
  [[ -f "$f" ]] || { fail "Profile not found."; pause; return; }
  read -rp "Delete profile metadata '$label'? [y/N]: " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] && rm -f -- "$f" && ok "Profile deleted."
  pause
}
