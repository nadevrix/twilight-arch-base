#!/bin/sh
# Launch ReGreet inside Cage on Wayland (adjust XKB_DEFAULT_LAYOUT: us, latam, es, etc.)
export XKB_DEFAULT_LAYOUT="${XKB_DEFAULT_LAYOUT:-us}"
export GDK_BACKEND=wayland
exec cage -s -- regreet --config /etc/greetd/regreet.toml --style /etc/greetd/regreet.css
