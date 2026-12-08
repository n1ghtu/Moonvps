#!/data/data/com.termux/files/usr/bin/bash
local_menu() {
  while true; do
    clear; banner
    echo -e "${WHITE}LOCAL LINUX${RESET}"
    echo "1) Install Debian"
    echo "2) Install Ubuntu"
    echo "3) List installed distributions"
    echo "4) Enter Debian"
    echo "5) Enter Ubuntu"
    echo "6) Remove a distribution"
    echo "0) Back"
    read -rp "Select: " c
    case "$c" in
      1) install_distro debian ;;
      2) install_distro ubuntu ;;
      3) proot-distro list 2>/dev/null || warn "proot-distro is not installed."; pause ;;
      4) enter_distro debian ;;
      5) enter_distro ubuntu ;;
      6) remove_distro ;;
      0) return ;;
      *) warn "Invalid option."; sleep 1 ;;
    esac
  done
}
install_distro() {
  local distro="$1"
  if ! has_cmd proot-distro; then
    fail "proot-distro is missing. Run ./install.sh first."; pause; return
  fi
  echo "This installs $distro in Termux user space (not a full VM)."
  read -rp "Continue? [y/N]: " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || return
  proot-distro install "$distro" && ok "$distro installed." || fail "Installation failed."
  pause
}
enter_distro() {
  local distro="$1"
  has_cmd proot-distro || { fail "Install proot-distro first."; pause; return; }
  proot-distro login "$distro"
}
remove_distro() {
  has_cmd proot-distro || { fail "Install proot-distro first."; pause; return; }
  read -rp "Distribution name to remove (debian/ubuntu): " distro
  [[ "$distro" == "debian" || "$distro" == "ubuntu" ]] || { warn "Only Debian or Ubuntu accepted."; pause; return; }
  read -rp "This deletes that local Linux environment. Type DELETE to confirm: " confirm
  [[ "$confirm" == "DELETE" ]] || return
  proot-distro remove "$distro" && ok "Removed $distro."
  pause
}
