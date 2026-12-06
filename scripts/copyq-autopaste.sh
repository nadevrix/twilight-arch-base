#!/bin/bash
# Wayland auto-paste helper for CopyQ (detaches cleanly before typing via wtype)
setsid -f bash -c 'sleep 0.30; wtype -- "$1"' _ "$1"
