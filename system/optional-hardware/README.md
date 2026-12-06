# Optional Hardware Workarounds

These scripts are **NOT** applied automatically because they target specific laptop/chipset bugs:

## 1. `intel-rapl/` (Intel mobile CPUs with undersized chargers / thermal throttling)
- Caps CPU package power via RAPL (`PL1=12W`, `PL2=22W`, `PL4=30W`) and sets EPP to `balance_power`.
- Includes `intel-rapl.modules-load.conf` (load `intel_rapl_msr` before `thermald`), `rapl-cap.service`, and `rapl-cap.sleep` (re-applies limits after S3 resume).
- **Do NOT install** on AMD systems, desktops, or laptops with adequate cooling/90W+ adapters unless you adjust `PL1`/`PL2`/`PL4` first.

## 2. `hp-alc236-audio/` (Realtek ALC236 silent speaker / false jack bug)
- Disables ALSA `Auto-Mute Mode` and unmutes `Speaker`/`Headphone`/`Master` on `hw:0`.
- Only use if your laptop boots with analog speakers muted when nothing is plugged into the 3.5mm jack.

## 3. `usb-camera/` (Laptop UVC webcam dropouts / autosuspend heating)
- Prevents the Linux `uvcvideo` driver from re-enabling USB `autosuspend` (`power/control=auto`) when binding after boot.
- See `usb-camera/README.md` before applying (depends on `lsusb` webcam type; Intel IPU6/MIPI cameras may instead need `pipewire-libcamera`).
