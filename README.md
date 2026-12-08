# 🌙 MOONVPS MAKER #1

**A Termux-first VPS / Linux environment manager with optional cloud-server management over SSH.**  
Credits: **N1GHTU**

> MoonVPS does not magically turn Android into a cloud VPS or guarantee 24/7 uptime. Local environments run inside Termux/ proot and may be paused or killed by Android. Cloud mode manages servers you already own or rent through SSH.

## Features
- Works in normal Termux (no root required) and supports optional rooted-device detection.
- Local Linux environment setup using `proot-distro` (Debian or Ubuntu).
- Interactive terminal dashboard with status, device stats, and menu.
- Cloud server profiles over SSH (Termius-compatible SSH access).
- Remote status, system info, service status, reboot, and command execution with confirmation.
- Backup of MoonVPS configuration.
- No hard-coded passwords, API keys, or hidden remote access.
- Clear distinction between local Android environment and real cloud VPS.

## Requirements
- Android with Termux from F-Droid or the official Termux GitHub releases.
- Internet connection for package installation and remote SSH.
- Optional: an existing Linux VPS with SSH enabled for cloud mode.
- Termius is optional; it can connect to the same SSH server using the host, port, username, and key.

## Install in Termux
```bash
pkg update -y
pkg install -y git
git clone https://github.com/YOUR-USERNAME/moonvps-maker-1.git
cd moonvps-maker-1
chmod +x install.sh moonvps
./install.sh
./moonvps
```

Installer installs Termux packages only. It does not root the phone or bypass Android security.

## Local mode
Choose **Local Linux** → **Install Debian** or **Install Ubuntu**. This uses `proot-distro`, which creates a user-space Linux environment. It is not a full virtual machine and does not provide a separate kernel or guaranteed public IP.

To enter manually:
```bash
proot-distro login debian
```

## Cloud mode
Choose **Cloud servers** → **Add SSH profile**. Enter:
- A label
- Hostname or IP
- SSH port
- Linux username
- Path to an SSH private key (recommended)

Create an SSH key:
```bash
ssh-keygen -t ed25519 -C moonvps-termux
```
Copy the public key to your VPS using your provider's console or a trusted `ssh-copy-id` workflow. Never paste a private key into chats or commit it to GitHub.

MoonVPS stores profile metadata in `~/.config/moonvps/profiles`. Private keys remain where you created them. Config files are permission-restricted.

Cloud actions use standard SSH. They work with Termius because Termius uses the same SSH protocol. MoonVPS does not create paid cloud instances automatically; provider provisioning requires provider-specific API credentials and is intentionally not simulated.

## 24/7 uptime
- **Local Android:** not guaranteed. Android battery optimization, thermal controls, reboot, app suspension, and network changes can stop processes. `termux-wake-lock` can reduce sleep interruptions but is not an uptime guarantee.
- **Cloud VPS:** uptime depends on your provider and server configuration. Use a reputable provider, systemd services, monitoring, and backups.

## Security
- Use SSH keys rather than passwords.
- Keep Android, Termux, and the remote server updated.
- Do not expose SSH to the whole internet without firewall controls.
- Review commands before confirming.
- Never run this project as root unless you specifically understand why. Root is detected for information; the tool does not request or grant root.
- Do not upload `~/.config/moonvps/`, private keys, or backups containing secrets.

## Project layout
```text
moonvps-maker-1/
├── moonvps
├── install.sh
├── lib/
│   ├── common.sh
│   ├── local.sh
│   └── cloud.sh
├── .gitignore
└── LICENSE
```

## GitHub publishing
Create a new empty GitHub repository named `moonvps-maker-1`, then:
```bash
git init
git add .
git commit -m "Initial release: MoonVPS Maker #1"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/moonvps-maker-1.git
git push -u origin main
```

**Credits:** N1GHTU
