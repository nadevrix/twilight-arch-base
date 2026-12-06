# Twilight Arch Base — Hyprland Minimal Setup

Base limpia, ligera y documentada para **Arch Linux + Hyprland (Lua v0.57+)** con estética **Twilight Frosted Glass** (inspirada en macOS minimal / vidrio esmerilado ligero) y optimizaciones reales de RAM, batería y estabilidad.

> **Pensado tanto para instalación manual como para agentes de IA:** incluye [AGENTS.md](AGENTS.md) / `CLAUDE.md` para que cualquier IA inspeccione tu GPU, CPU, backlight, monitor y teclado, instale los drivers adecuados y adapte el escritorio automáticamente.

---

## Qué incluye

- **Login Wayland (`greetd` + `ReGreet` + `cage`)**: sustituye gestores pesados en Xorg, desbloquea `gnome-keyring` por PAM, salta directo a contraseña (`skip_selection = true`) y usa CSS de cristal oscuro sin bordes rotos ni azul por defecto de Adwaita.
- **Bloqueo (`hyprlock` + `hypridle`)**: reloj grande arriba + avatar circular y campo en cápsula translúcida abajo; bloqueo automático a los 10 min, pantalla off a los 12 min y suspensión a los 20 min.
- **Escritorio unificado**:
  - **Hyprland (`hyprland.lua`)**: bordes finos `1px` traslúcidos, esquinas `10px`, blur ligero de 1 pasada (`passes = 1`) en barras/menús/terminal y terminal desplegable tipo quake (`Super+S`).
  - **Waybar**: barra flotante superior con workspaces en cápsula, reloj, MPRIS, métricas del sistema y campana de notificaciones.
  - **Rofi**: lanzador centrado estilo Spotlight (`Super+D`, `Super+Tab`, menú de energía `Super+X`).
  - **SwayNC**: centro de control esmerilado (`Super+N`) con sliders de volumen/brillo y fila única de 5 accesos rápidos.
  - **Terminal y apps**: **Kitty** traslúcida, **Starship**, **btop** (`twilight-glass`), **Fastfetch** y acentos **GTK3/GTK4**.
- **Productividad Wayland**:
  - **CopyQ + `wtype`**: historial con miniaturas (`Super+V`) y auto-pegado directo al pulsar `Enter`.
  - **Chromium Wayland**: flag `--ozone-platform-hint=auto` para compartir pantalla correctamente vía `xdg-desktop-portal-hyprland`.
- **Optimización de RAM y energía**:
  - `zram` con compresión `zstd` + `vm.swappiness=180`.
  - `systemd-oomd` aislado solo a `app.slice` (no mata el compositor).
  - Apagado limpio de UPower al `5%` en laptops para evitar descargas profundas.

---

## Instalación rápida

### Opción A — Con tu agente de IA
Clona el repo y pídele a tu IA (Claude Code, Codex, Antigravity, etc.):
> *"Lee `AGENTS.md` e instala y adapta este sistema base a mi hardware y usuario."*

### Opción B — Manual
1. **Instalar paquetes base** (añade antes los drivers de tu CPU/GPU según `AGENTS.md`):
   ```bash
   sudo pacman -S --needed - < packages/core-desktop.txt
   sudo pacman -S --needed - < packages/optional-tools.txt   # opcional
   ```
2. **Desplegar dotfiles, scripts y fondos (sin root)**:
   ```bash
   ./install.sh
   ```
3. **Aplicar optimizaciones universales y login gráfico (con `sudo`)**:
   ```bash
   sudo ./system/optimization/apply-universal.sh
   sudo ./system/greetd/apply-greetd.sh
   ```
4. **Revisar atajos principales (`Super` = tecla Windows)**:
   - `Super+Enter` terminal · `Super+S` terminal desplegable · `Super+D` apps · `Super+R` comandos · `Super+Tab` ventanas
   - `Super+V` portapapeles · `Super+N` centro de control · `Super+L` bloquear · `Super+X` energía/wallpaper
   - `Print` captura región · `Shift+Print` captura completa · `Super+Q` cerrar · `Super+Shift+Q` matar árbol completo · `Super+K` cerrar procesos en 2do plano · `Super+Space` flotar

---

## Hardware específico (`system/optional-hardware/`)

Los parches exclusivos de laptop (como límites térmicos/eléctricos **Intel RAPL** o corrección de **Realtek ALC236 Auto-Mute**) están **separados** en `system/optional-hardware/` y **no se aplican por defecto** para no afectar equipos AMD, NVIDIA o de escritorio.

## Estructura del repositorio

```text
├── AGENTS.md / CLAUDE.md       # Instrucciones para que una IA adapte drivers y hardware
├── assets/                     # Wallpapers crepusculares y avatar neutral
├── dotfiles/                   # Configs modularizadas para GNU stow (hypr, waybar, rofi, swaync, kitty, ...)
├── packages/                   # core-desktop.txt (base mínima) y optional-tools.txt (CLI/navegadores)
├── scripts/                    # power-menu, kill-active-tree, rofi-kill, ptmouse.py, copyq-autopaste
├── system/greetd/              # ReGreet + Cage + PAM (gnome-keyring)
├── system/optimization/        # zram + swappiness=180, oomd app.slice, UPower 5%, Chromium Wayland
└── system/optional-hardware/   # Fixes opcionales aislados (Intel RAPL / Realtek ALC236)
```
