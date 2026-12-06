#!/bin/sh
# Launch ReGreet inside Cage on Wayland (adjust XKB_DEFAULT_LAYOUT: us, latam, es, etc.)
export XKB_DEFAULT_LAYOUT="${XKB_DEFAULT_LAYOUT:-us}"
export GDK_BACKEND=wayland
export XCURSOR_THEME=Vimix-cursors
export XCURSOR_SIZE=24
export XDG_CACHE_HOME=/tmp/greeter-cache
mkdir -p "$XDG_CACHE_HOME" 2>/dev/null || true
exec cage -s -- regreet --config /etc/greetd/regreet.toml --style /etc/greetd/regreet.css
