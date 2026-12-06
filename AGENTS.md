# AI Agent Adaptation Blueprint (`AGENTS.md`)

This repository is a clean, lightweight **Arch Linux + Hyprland (0.57+ Lua)** desktop and performance base (**Twilight Frosted Glass**). When asked by a user to install or adapt this repository to their machine, follow these steps **without blindly copying hardware-specific workarounds**.

## 1. Detect the Target Machine First
Run read-only inspection before installing GPU drivers or hardware tweaks:
- **CPU**: `lscpu | grep -E 'Model name|Vendor ID'`
- **GPU**: `lspci | grep -iE 'vga|3d|display'`
- **Monitor(s)**: `hyprctl monitors` (if in Hyprland) or inspect `/sys/class/drm/*/status`
- **Backlight device** (laptops only): `ls /sys/class/backlight`
- **Thermal sensor (`hwmon`)**: `grep -H . /sys/class/hwmon/*/name`
- **Keyboard layout**: `localectl status`
- **Battery presence**: `ls /sys/class/power_supply/BAT* 2>/dev/null`

## 2. Install Appropriate GPU & Microcode Packages (Official Arch Repos Only)
Install base packages from `packages/core-desktop.txt` (and `packages/optional-tools.txt` if requested), then add **hardware-matched packages**:
- **Intel CPU + iGPU**: `intel-ucode`, `mesa`, `vulkan-intel`, `intel-media-driver` (12th+ gen / Iris Xe / UHD), `thermald`
- **AMD CPU + iGPU/dGPU**: `amd-ucode`, `mesa`, `vulkan-radeon`, `libva-mesa-driver`
- **NVIDIA**: `nvidia-open` (or `nvidia` for pre-Turing) + set required Hyprland DRM/GBM env vars (`LIBVA_DRIVER_NAME=nvidia`, `NVD_BACKEND=direct`) inside `dotfiles/hypr/.config/hypr/hyprland.lua` and check blur performance.
- **Audio**: `sof-firmware` if `aplay -l` shows SOF DSP laptops.

## 3. Adapt User & Hardware Configs
1. Run `./install.sh` (non-root) to deploy wallpapers (`~/.local/share/wallpapers/`), helper scripts (`~/.local/bin/`), user `systemd-oomd` `app.slice` drop-in, detect keyboard/backlight/name, and stow dotfiles.
2. Check **Waybar temperature** (`dotfiles/waybar/.config/waybar/config.jsonc`): if `"temperature"` picks the wrong sensor, inspect `/sys/class/hwmon/*/name` (`coretemp` on Intel, `k10temp` on AMD) and set `"hwmon-path-abs"` + `"input-filename"` explicitly.
3. Check **SwayNC backlight** (`dotfiles/swaync/.config/swaync/config.json`): on desktops with no `/sys/class/backlight/*`, remove `"backlight"` from `"widgets"`.
4. Check **Hyprland monitor/blur**: `dotfiles/hypr/.config/hypr/hyprland.lua` uses 1-pass blur (`passes = 1`). On low-end GPUs or strict battery life, set `blur.enabled = false`. For HiDPI screens (`2K`/`4K`), adjust `hl.monitor({ scale = 1.5 })` or `scale = 2`.
5. Check **CopyQ auto-paste**: append `system/optimization/copyq-autopaste.command.ini` to `~/.config/copyq/copyq-commands.ini` while `copyq` is stopped (replacing `__HOME__` with the user's `$HOME`).

## 4. System-Level Optimizations & Login (Ask User Before `sudo`)
- **Universal (`system/optimization/apply-universal.sh`)**: installs `zram-generator` (`zstd`, full RAM size, `vm.swappiness=180`), `/etc/chromium-flags.conf` (`--ozone-platform-hint=auto` for Wayland screen sharing), UPower clean shutdown at `5%` (laptops only), `systemd-journald` cap (`SystemMaxUse=150M`), enables `systemd-oomd`, and enables weekly `fstrim.timer` when an SSD/NVMe is present.
- **Kernel sleep, Intel PSR & pacman checks (evaluate per machine)**:
  - Check `cat /sys/power/mem_sleep`: if `[s2idle]` causes battery drain or wake hangs and `deep` is listed, consider adding `mem_sleep_default=deep` to the bootloader cmdline after testing S3 wake.
  - On Intel GPUs (`i915`) experiencing display flicker or micro-freezes, evaluate `i915.enable_psr=0`.
  - Enable `ParallelDownloads = 5` in `/etc/pacman.conf` if still commented out.
- **Login (`system/greetd/apply-greetd.sh`)**: replaces heavy Xorg display managers (SDDM/GDM/LightDM) with lightweight Wayland `greetd` + `greetd-regreet` + `cage` and unlocks `gnome-keyring` via PAM. Verify `XKB_DEFAULT_LAYOUT` in `system/greetd/launch-regreet.sh` matches the user's keyboard.
- **Optional hardware (`system/optional-hardware/`)**: ONLY suggest `intel-rapl` if the laptop suffers thermal throttling or power-adapter brownouts, `hp-alc236-audio` ONLY if Realtek speakers stay muted on boot, and `usb-camera/` ONLY after checking `lsusb` and `/sys/bus/usb/devices/*/power/control` if an internal UVC webcam suffers autosuspend dropouts/heating (or install `pipewire-libcamera` if it uses MIPI/libcamera instead of UVC).
- **Optional repos (`docs/blackarch-y-repos.md`)**: Do NOT enable `[blackarch]`, `[multilib]` (x86 32-bit), or third-party `x86-64-v3` repos automatically. Only follow `docs/blackarch-y-repos.md` when explicitly requested (verify `strap.sh` checksum live, install individual BlackArch packages selectively, never install the `blackarch` meta-package, and never install sensitive AUR binaries without reviewing `PKGBUILD`).

## 5. Verification Before Finishing
- Run `Hyprland --verify-config` (expect `config ok`) and `hyprctl configerrors` (expect empty output).
- Test Waybar (`waybar`), SwayNC (`swaync-client -R && swaync-client -rs`), and ReGreet (`regreet --demo --config system/greetd/regreet.toml --style system/greetd/regreet.css`) before rebooting.
