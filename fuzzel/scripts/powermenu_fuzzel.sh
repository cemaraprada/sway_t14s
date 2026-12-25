#!/usr/bin/env bash
set -euo pipefail

entries=$'  Lock\n  Reboot\n  Shutdown'

selected=$(printf '%s\n' "$entries" | fuzzel --dmenu --prompt="Session  " --placeholder="" --lines=3 --width=26 --horizontal-pad=16 --vertical-pad=10 --inner-pad=8)

case "$selected" in
    *Lock*)
        pkill -x waycal 2>/dev/null || true
        exec swaylock -f --show-failed-attempts --indicator-idle-visible
        ;;
    *Reboot*)
        sudo -n reboot 2>/dev/null || loginctl reboot || sudo reboot
        ;;
    *Shutdown*)
        sudo -n poweroff 2>/dev/null || loginctl poweroff || sudo poweroff
        ;;
esac
