# USB UVC Webcam Stability & Thermal Fix (Laptops)

## Por qué fallan o "se calientan/queman" las webcams en laptops con Arch
1. **`uvcvideo` activa USB `autosuspend` por defecto (`power/control = auto`, `2000 ms`):** tras 2 s sin uso corta la alimentación del sensor y la despierta cuando navegador, Discord o PipeWire/WirePlumber consultan `/dev/video0`. En módulos UVC económicos (Luxvisions, Realtek, Sunplus, Chicony), esos ciclos causan desconexiones del bus USB o cuelgues de firmware.
2. **Descriptores abiertos en bucle:** si una app o un sondeo queda reintentando sobre una cámara colgada por autosuspend, el módulo tras el marco fino de la pantalla (sin disipador) se mantiene energizado y se calienta continuamente.
3. **Por qué una regla `50-*.rules` normal suele fallar:** aunque fijes `power/control="on"` en `ACTION=="add"`, cuando el kernel carga `uvcvideo` (`uvc_probe()`), el propio driver vuelve a poner `power/control` en `auto`.

## Diagnóstico rápido
```bash
# 1. Ver ID USB y modelo de cámara
lsusb

# 2. Comprobar estado actual de suspensión de energía (buscar tu dispositivo USB)
grep -H . /sys/bus/usb/devices/*/idVendor /sys/bus/usb/devices/*/power/control /sys/bus/usb/devices/*/power/runtime_status 2>/dev/null

# 3. Ver si algún proceso dejó abierto /dev/video0
lsof /dev/video0 2>/dev/null || true
```

## Aplicar solución (para webcams UVC USB)
1. Si tu webcam aparece como `fixed` (o tras editar `XXXX:YYYY` en `99-usb-camera-nosuspend.rules` si marca `unknown`), copia la regla con `sudo`:
   ```bash
   sudo install -D -m 644 system/optional-hardware/usb-camera/99-usb-camera-nosuspend.rules /etc/udev/rules.d/99-usb-camera-nosuspend.rules
   sudo udevadm control --reload-rules
   sudo udevadm trigger --subsystem-match=usb --action=bind
   ```
2. Verifica que `cat /sys/bus/usb/devices/<puerto>/power/control` devuelva **`on`**.

## Excepción: cámaras MIPI / Intel IPU6 modernas
Si `lsusb` **no** muestra ninguna cámara y `journalctl -b` / `wireplumber` indica `api.libcamera.enum.manager could not be loaded`, instala el soporte oficial:
```bash
sudo pacman -S --needed pipewire-libcamera
```
