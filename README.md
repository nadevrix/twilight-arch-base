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
  - **CopyQ + `wtype`**: historial con miniaturas (`Super+V`, tope `50` ítems / `10 MB` máx. y tarjetas compactas para scroll fluido sin saltos) y auto-pegado directo al pulsar `Enter`.
  - **SwayNC (`Super+N` / `Super+Shift+N`)**: centro de control en RAM sin acumulación en disco, avisos `Low` efímeros (`transient`) y limpieza rápida con `Super+Shift+N`.
  - **Chromium Wayland**: flag `--ozone-platform-hint=auto` para compartir pantalla correctamente vía `xdg-desktop-portal-hyprland`.
- **Optimización de RAM, disco y energía**:
  - `zram` con compresión `zstd` + `vm.swappiness=180`.
  - `systemd-oomd` aislado solo a `app.slice` (no mata el compositor).
  - Apagado limpio de UPower al `5%` en laptops para evitar descargas profundas.
  - `fstrim.timer` semanal en SSD/NVMe y límite `SystemMaxUse=150M` en `systemd-journald`.
- **Capas opcionales documentadas**: guía paso a paso para conectar **[BlackArch](docs/blackarch-y-repos.md)** de forma selectiva (sin meta-paquetes de 50 GB), habilitar **`[multilib]` (x86 32-bit)** o evaluar **`x86-64-v3`**.

---

## Consumo real del sistema (medido en vivo)

Medido con `/proc/*/smaps_rollup` (**PSS** real, sin contar memoria compartida dos veces) sobre una laptop Intel Core i5-1235U / Iris Xe con 8 GB de RAM y kernel `7.3.x`:

| Componente en sesión | Consumo PSS aprox. | Nota |
|---|---|---|
| **Hyprland (`0.57+` Lua)** | ~`116 MiB` | Blur ligero de 1 pasada activado |
| **Waybar** | ~`41 MiB` | Telemetría en vivo (`temperature`, `cpu`, `memory`, `battery`) |
| **CopyQ (`--start-server`)** | ~`40 MiB` | Historial con miniaturas de imagen |
| **hyprpaper** | ~`31 MiB` | Fondo `1366×768` sin texto splash |
| **SwayNC** | ~`28 MiB` | Centro de control + sliders |
| **Polkit + Red (`hyprpolkitagent`, `nm-applet`)** | ~`40 MiB` | Permisos GUI + icono WiFi |
| **Audio (`pipewire`, `wireplumber`)** | ~`19 MiB` | Stack PipeWire completo |
| **hypridle** | ~`1.2 MiB` | Lock/DPMS/suspend automáticos |
| **Total escritorio base en reposo** | **~`317 MiB` PSS** | — |

- **Swap en RAM (`zram0`):** ~`7.4 GiB` comprimidos con `zstd` (`swappiness = 180`), sin thrashing de disco.
- **Login en arranque (`greetd` + `ReGreet` + `cage`):** al iniciar Hyprland, `cage` y `regreet` terminan por completo, ahorrando ~`110+ MiB` residentes frente a mantener un servidor Xorg/SDDM vivo en segundo plano.
- **Monitoreo en vivo en barra:** Waybar muestra temperatura CPU (``), uso de CPU (``), porcentaje y GB de RAM en tooltip (``) y batería (``); y `Super+K` permite cerrar procesos en segundo plano que queden tras cerrar una app Electron o navegador.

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
   - `Super+V` portapapeles · `Super+N` centro de control (`Super+Shift+N` limpiar) · `Super+L` bloquear · `Super+X` energía/wallpaper
   - `Print` captura región · `Shift+Print` captura completa · `Super+Q` cerrar · `Super+Shift+Q` matar árbol completo · `Super+K` cerrar procesos en 2do plano · `Super+Space` flotar

---

## Hardware específico y repos opcionales

- **Hardware de laptop (`system/optional-hardware/`):** los parches exclusivos (límites térmicos/eléctricos **Intel RAPL**, corrección **Realtek ALC236 Auto-Mute** o regla **`uvcvideo` para webcams USB**) están **separados** y **no se aplican por defecto** para no afectar equipos AMD, NVIDIA o de escritorio.
- **BlackArch selectivo, `[multilib]` x86 y `x86-64-v3` (`docs/blackarch-y-repos.md`):** consulta [docs/blackarch-y-repos.md](docs/blackarch-y-repos.md) si quieres añadir herramientas de seguridad bajo demanda o compatibilidad de 32 bits sin romper la ligereza de la base.

## Estructura del repositorio

```text
├── AGENTS.md / CLAUDE.md       # Instrucciones para que una IA adapte drivers y hardware
├── assets/                     # Wallpapers crepusculares y avatar neutral
├── docs/blackarch-y-repos.md   # Guía BlackArch selectivo + tutorial + [multilib] x86 / x86-64-v3
├── dotfiles/                   # Configs modularizadas para GNU stow (hypr, waybar, rofi, swaync, kitty, ...)
├── packages/                   # core-desktop.txt (base mínima) y optional-tools.txt (CLI/navegadores)
├── scripts/                    # power-menu, kill-active-tree, rofi-kill, ptmouse.py, copyq-autopaste
├── system/greetd/              # ReGreet + Cage + PAM (gnome-keyring)
├── system/optimization/        # zram + swappiness=180, oomd app.slice, UPower 5%, journald 150M, fstrim, Chromium Wayland
└── system/optional-hardware/   # Fixes opcionales aislados (Intel RAPL / Realtek ALC236 / Webcam UVC)
```
