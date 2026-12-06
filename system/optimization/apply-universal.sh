#!/usr/bin/env bash
# Universal Arch Wayland optimizations (safe on Intel/AMD/NVIDIA laptops & desktops)
set -euo pipefail

if [[ ${EUID} -ne 0 ]]; then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> 1. zram (zstd swap in RAM) + swappiness=180"
install -D -m 644 "$SCRIPT_DIR/zram-generator.conf" /etc/systemd/zram-generator.conf
install -D -m 644 "$SCRIPT_DIR/99-zram-swappiness.conf" /etc/sysctl.d/99-zram-swappiness.conf
sysctl -p /etc/sysctl.d/99-zram-swappiness.conf || true

echo "==> 2. Chromium Wayland portal flag (screen sharing support)"
install -D -m 644 "$SCRIPT_DIR/chromium-flags.conf" /etc/chromium-flags.conf

if compgen -G "/sys/class/power_supply/BAT*" > /dev/null; then
    echo "==> 3. Laptop battery detected: UPower clean poweroff at 5%"
    install -D -m 644 "$SCRIPT_DIR/90-critical-power.conf" /etc/UPower/UPower.conf.d/90-critical-power.conf
    systemctl restart upower.service || true
else
    echo "==> 3. No battery detected (desktop): skipping UPower critical battery rule"
fi

echo "==> 4. systemd-oomd"
systemctl enable --now systemd-oomd.service || true

echo "==> 5. systemd-journald size limit (150M)"
install -D -m 644 "$SCRIPT_DIR/60-journal-size.conf" /etc/systemd/journald.conf.d/60-journal-size.conf
systemctl restart systemd-journald.service || true
journalctl --vacuum-size=150M || true

has_ssd=0
for rot in /sys/block/*/queue/rotational; do
    dev="${rot%/queue/rotational}"
    dev="${dev##*/}"
    case "$dev" in zram*|loop*|ram*) continue ;; esac
    if [[ -f "$rot" ]] && grep -qx '0' "$rot"; then
        has_ssd=1
        break
    fi
done

if (( has_ssd )); then
    echo "==> 6. SSD/NVMe detected: enabling weekly fstrim.timer"
    systemctl enable --now fstrim.timer || true
else
    echo "==> 6. No SSD/NVMe rotational=0 disk detected: skipping fstrim.timer"
fi

echo "Done. Also copy 50-app-slice-oomd.conf to ~/.config/systemd/user/app.slice.d/50-oomd.conf (done by install.sh)."
