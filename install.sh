#!/usr/bin/env bash
# User-space installer for Twilight Arch Base (no root required)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

for cmd in stow python3; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "Missing required tool '$cmd'. Install packages/core-desktop.txt first." >&2; exit 1; }
done

echo "==> Installing assets and helper scripts"
mkdir -p "$HOME/.local/share/wallpapers" "$HOME/.local/bin" "$HOME/.config/systemd/user/app.slice.d"
cp -f "$REPO_ROOT/assets/wallpapers/twilight-desktop.png" "$HOME/.local/share/wallpapers/twilight-desktop.png"
cp -f "$REPO_ROOT/assets/wallpapers/twilight-login.png" "$HOME/.local/share/wallpapers/twilight-login.png"
if [[ ! -e "$HOME/.face.icon" ]]; then
    cp -f "$REPO_ROOT/assets/avatar.png" "$HOME/.face.icon"
fi

install -m 755 "$REPO_ROOT/scripts/power-menu" "$HOME/.local/bin/power-menu"
install -m 755 "$REPO_ROOT/scripts/ptmouse.py" "$HOME/.local/bin/ptmouse.py"
install -m 755 "$REPO_ROOT/scripts/copyq-autopaste.sh" "$HOME/.local/bin/copyq-autopaste.sh"
install -m 755 "$REPO_ROOT/scripts/kill-active-tree" "$HOME/.local/bin/kill-active-tree"
install -m 755 "$REPO_ROOT/scripts/rofi-kill" "$HOME/.local/bin/rofi-kill"
install -m 644 "$REPO_ROOT/system/optimization/50-app-slice-oomd.conf" "$HOME/.config/systemd/user/app.slice.d/50-oomd.conf"

echo "==> Auto-detecting local user profile & hardware paths"
FULL_NAME="$(getent passwd "$USER" | cut -d: -f5 | cut -d, -f1 || true)"
[[ -n "$FULL_NAME" ]] || FULL_NAME="$USER"

KB_LAYOUT="us"
if command -v localectl >/dev/null 2>&1; then
    detected_kb="$(localectl status 2>/dev/null | awk -F': ' '/X11 Layout/ {print $2}' | tr -d ' ' | cut -d, -f1 || true)"
    [[ -n "$detected_kb" && "$detected_kb" != "(unset)" ]] && KB_LAYOUT="$detected_kb"
fi

BACKLIGHT_DEV=""
if compgen -G "/sys/class/backlight/*" > /dev/null; then
    BACKLIGHT_DEV="$(basename "$(ls -d /sys/class/backlight/* | head -n1)")"
fi

python3 - "$REPO_ROOT" "$FULL_NAME" "$KB_LAYOUT" "$BACKLIGHT_DEV" <<'PY'
import pathlib, re, sys

root = pathlib.Path(sys.argv[1])
full_name, kb_layout, backlight_dev = sys.argv[2], sys.argv[3], sys.argv[4]

hyprlock = root / "dotfiles/hypr/.config/hypr/hyprlock.conf"
txt = hyprlock.read_text()
txt = re.sub(r'^(\s*text\s*=\s*)\$USER$', rf'\g<1>{full_name}', txt, flags=re.M)
hyprlock.write_text(txt)

hyprland = root / "dotfiles/hypr/.config/hypr/hyprland.lua"
hl = hyprland.read_text()
hl = re.sub(r'kb_layout\s*=\s*"[^"]+"', f'kb_layout    = "{kb_layout}"', hl)
hyprland.write_text(hl)

launch = root / "system/greetd/launch-regreet.sh"
ltxt = launch.read_text()
ltxt = re.sub(r'XKB_DEFAULT_LAYOUT="\$\{XKB_DEFAULT_LAYOUT:-[^}]+\}"', f'XKB_DEFAULT_LAYOUT="${{XKB_DEFAULT_LAYOUT:-{kb_layout}}}"', ltxt)
launch.write_text(ltxt)

if backlight_dev:
    swaync = root / "dotfiles/swaync/.config/swaync/config.json"
    stxt = swaync.read_text()
    stxt = re.sub(r'"device":\s*"[^"]+"', f'"device": "{backlight_dev}"', stxt)
    swaync.write_text(stxt)
PY

echo "    User display name: $FULL_NAME | Keyboard: $KB_LAYOUT | Backlight: ${BACKLIGHT_DEV:-none}"

echo "==> Backing up conflicting non-symlink configs & linking dotfiles with GNU stow"
STOW_PKGS=(bash btop fastfetch gtk-3.0 gtk-4.0 hypr kitty rofi starship swaync waybar)

for pkg in "${STOW_PKGS[@]}"; do
    while IFS= read -r -d '' src; do
        rel="${src#"$REPO_ROOT/dotfiles/$pkg/"}"
        dest="$HOME/$rel"
        if [[ -e "$dest" && ! -L "$dest" ]]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            mv "$dest" "$BACKUP_DIR/$rel"
        fi
    done < <(find "$REPO_ROOT/dotfiles/$pkg" -type f -print0)
done

stow --restow -d "$REPO_ROOT/dotfiles" -t "$HOME" "${STOW_PKGS[@]}"

if [[ -d "$BACKUP_DIR" ]]; then
    echo "    Previous files backed up to: $BACKUP_DIR"
fi

if [[ -f "$HOME/.config/btop/btop.conf" ]]; then
    sed -i 's/^color_theme = .*/color_theme = "twilight-glass"/' "$HOME/.config/btop/btop.conf" || true
else
    mkdir -p "$HOME/.config/btop"
    echo 'color_theme = "twilight-glass"' > "$HOME/.config/btop/btop.conf"
fi

if [[ ! -e "$HOME/.config/copyq/copyq.conf" ]]; then
    install -D -m 644 "$REPO_ROOT/system/optimization/copyq-defaults.conf" "$HOME/.config/copyq/copyq.conf"
elif ! pgrep -x copyq >/dev/null 2>&1; then
    cp -f "$HOME/.config/copyq/copyq.conf" "$HOME/.config/copyq/copyq.conf.bak"
    install -D -m 644 "$REPO_ROOT/system/optimization/copyq-defaults.conf" "$HOME/.config/copyq/copyq.conf"
fi

systemctl --user enable --now swaync.service >/dev/null 2>&1 || true
systemctl --user daemon-reload >/dev/null 2>&1 || true

echo
echo "User dotfiles ready! Next optional root steps:"
echo "  1. Universal tuning (zram, swappiness, oomd, Chromium Wayland): sudo $REPO_ROOT/system/optimization/apply-universal.sh"
echo "  2. Graphical Wayland login (greetd + ReGreet):                   sudo $REPO_ROOT/system/greetd/apply-greetd.sh"
