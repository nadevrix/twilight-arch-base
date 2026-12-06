#!/usr/bin/env bash
# Deploy greetd + ReGreet + Cage login screen (run with sudo)
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WALL="$REPO_ROOT/assets/wallpapers/twilight-login.png"

install -d -m 755 /etc/greetd /etc/greetd/icons/default /etc/greetd/xdg/gtk-4.0
install -m 644 "$SCRIPT_DIR/config.toml" /etc/greetd/config.toml
install -m 644 "$SCRIPT_DIR/regreet.toml" /etc/greetd/regreet.toml
install -m 644 "$SCRIPT_DIR/regreet.css" /etc/greetd/regreet.css
install -m 755 "$SCRIPT_DIR/launch-regreet.sh" /etc/greetd/launch-regreet.sh
install -m 644 "$SCRIPT_DIR/icons-default.index.theme" /etc/greetd/icons/default/index.theme
install -m 644 "$SCRIPT_DIR/gtk4-settings.ini" /etc/greetd/xdg/gtk-4.0/settings.ini
install -m 644 "$WALL" /etc/greetd/wallpaper.png
install -m 644 "$SCRIPT_DIR/pam.d-greetd" /etc/pam.d/greetd

systemctl disable sddm.service 2>/dev/null || true
systemctl disable gdm.service 2>/dev/null || true
systemctl disable lightdm.service 2>/dev/null || true
systemctl enable greetd.service
echo "greetd + ReGreet deployed. Will take effect on next reboot."
