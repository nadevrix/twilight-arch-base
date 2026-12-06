# BlackArch selectivo, `[multilib]` (x86 32-bit) y `x86-64-v3`

La base de **Twilight Arch Base** se mantiene deliberadamente sobre **repos oficiales de Arch Linux** (`core` + `extra`) para reducir peso en disco, superficie de ataque y problemas de actualización parcial.

Esta guía explica cómo añadir **BlackArch**, soporte **x86 de 32 bits (`[multilib]`)** o evaluar repos **`x86-64-v3`** solo si los necesitas.

---

## 1. Conectar BlackArch Linux (modo selectivo, sin bloat)

> **Regla clave:** conecta el repositorio `[blackarch]` e instala **herramientas puntuales bajo demanda**. **Nunca** instales el meta-paquete `blackarch` ni `blackarch-officials` (~50 GB de herramientas y cientos de dependencias innecesarias).

### Paso 1: Descargar y verificar `strap.sh`

Descarga el instalador oficial y **verifica su SHA1 en vivo** contra [blackarch.org/downloads.html](https://blackarch.org/downloads.html) antes de ejecutarlo como `root`:

```bash
curl -O https://blackarch.org/strap.sh
sha1sum strap.sh
# Compara este hash con el publicado en https://blackarch.org/downloads.html
chmod +x strap.sh
sudo ./strap.sh
rm -f strap.sh
```

Esto instala `blackarch-mirrorlist`, importa las llaves PGP de BlackArch y añade al final de `/etc/pacman.conf`:

```ini
[blackarch]
Include = /etc/pacman.d/blackarch-mirrorlist
```

### Paso 2: Actualizar base y sistema completo

En Arch + BlackArch **nunca** hagas actualizaciones parciales (`pacman -Sy <paquete>`). Sincroniza todo primero:

```bash
sudo pacman -Syu
```

*(Si tienes pocos mirrors rápidos activos, descomenta los mirrors HTTPS más cercanos en `/etc/pacman.d/blackarch-mirrorlist`.)*

---

## 2. Mini-tutorial de uso e instalación en BlackArch

### Buscar herramientas y categorías

```bash
# Buscar una herramienta por nombre o descripción en todos los repos (incluyendo BlackArch)
pacman -Ss <nombre>

# Listar paquetes únicamente del repo [blackarch]
pacman -Sl blackarch | grep -i <termino>

# Ver todas las categorías (grupos) disponibles en BlackArch
pacman -Sg | grep '^blackarch-'
```

### Instalar herramientas sueltas (ejemplos frecuentes)

| Categoría | Paquetes recomendados | Ejemplo rápido de uso |
|---|---|---|
| **Red y Reconocimiento** | `nmap`, `masscan`, `amass` | `nmap -sV -sC -p- <target>` |
| **Web y APIs** | `burpsuite`, `ffuf`, `sqlmap`, `gobuster` | `ffuf -u https://host/FUZZ -w <lista> -mc 200,301` |
| **Ingeniería inversa / Binarios** | `ghidra`, `radare2`, `gdb` | `r2 -AA ./binario` |
| **Cripto y Cracking** | `hashcat`, `john` | `john --wordlist=<lista> hashes.txt` |
| **Diccionarios** | `seclists` | Listas en `/usr/share/seclists/` |

Instalación selectiva (sin meta-paquetes):

```bash
sudo pacman -Syu nmap burpsuite ffuf sqlmap
```

### Buenas prácticas de seguridad al auditar

- **Proyectos o PoCs desconocidos:** ejecútalos dentro de **Docker** o VM aislada, nunca directo en tu sistema anfitrión.
- **Paquetes AUR y dependencias:** evita helpers automáticos ciegos para herramientas críticas; revisa siempre el `PKGBUILD` antes de compilar desde AUR y valida lockfiles / scripts en `npm` o `pip`.

---

## 3. Soporte x86 de 32 bits (`[multilib]`) y nota sobre `x86-64-v3`

### A. Habilitar `[multilib]` (aplicaciones x86 de 32 bits en `x86_64`)

Solo es necesario si vas a usar **Steam, Wine, Proton** o binarios heredados de 32 bits. Si no lo necesitas, mantenerlo desactivado ahorra ~400+ MiB en paquetes `lib32-*`:

1. Edita `/etc/pacman.conf` y descomenta:
   ```ini
   [multilib]
   Include = /etc/pacman.d/mirrorlist
   ```
2. Actualiza la base de paquetes:
   ```bash
   sudo pacman -Syu
   ```
3. Si usas gráficas Intel/AMD con apps de 32 bits, añade luego `lib32-mesa` y el driver Vulkan correspondiente (`lib32-vulkan-intel` o `lib32-vulkan-radeon`).

### B. Nivel de instrucciones `x86-64-v3` (y por qué no viene CachyOS por defecto)

Las CPUs modernas (Intel Haswell/12ª gen+ o AMD Ryzen+) soportan binarios compilados con **`x86-64-v3`** (AVX/AVX2/FMA). Puedes comprobar si tu máquina lo soporta sin instalar nada:

```bash
/lib/ld-linux-x86-64.so.2 --help | grep x86-64-v
```

Por diseño, esta base **mantiene Arch Linux oficial (`core`/`extra`) y el kernel estándar `linux`** en lugar de añadir repositorios `x86-64-v3` de terceros (como CachyOS o ALHP):
- La ganancia en uso diario de escritorio/desarrollo es marginal frente a las mejoras reales de RAM (`zram`) y energía (RAPL).
- Evita conflictos de librerías (`openssl`, `libgit2`, módulos del kernel) y conserva verificación PGP directa de los mantenedores oficiales de Arch Linux.
