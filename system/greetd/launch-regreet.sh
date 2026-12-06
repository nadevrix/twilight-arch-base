#!/bin/sh
# Launch ReGreet inside Cage on Wayland (adjust XKB_DEFAULT_LAYOUT: us, latam, es, etc.)
export XKB_DEFAULT_LAYOUT="${XKB_DEFAULT_LAYOUT:-us}"
export GDK_BACKEND=wayland
export GTK_THEME=adw-gtk3-dark
export GDK_DEBUG=no-portals
export GTK_USE_PORTAL=0
export ADW_DISABLE_PORTAL=1
export NO_AT_BRIDGE=1
export XCURSOR_PATH=/etc/greetd/icons:/usr/share/icons
export XCURSOR_THEME=Vimix-cursors
export XCURSOR_SIZE=24
export XDG_CONFIG_HOME=/etc/greetd/xdg
export HOME=/tmp/greeter-home
export XDG_CACHE_HOME=/tmp/greeter-home/.cache
mkdir -p "$XDG_CACHE_HOME" 2>/dev/null || true
export DBUS_SESSION_BUS_ADDRESS=""
exec cage -s -- regreet --config /etc/greetd/regreet.toml --style /etc/greetd/regreet.css
