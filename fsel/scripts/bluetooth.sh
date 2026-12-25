#!/usr/bin/env bash
# Bluetooth menu — fsel dmenu mode.
# Run inside a terminal, e.g. foot --app-id=launcher -e bluetooth.sh
# --status and --toggle remain UI-free so bar widgets can call them directly.

set -o pipefail

FSEL_BIN="${FSEL_BIN:-fsel}"
BT_SCAN_SECONDS=${BT_SCAN_SECONDS:-8}

bt_powered() {
    bluetoothctl show 2>/dev/null | awk -F': ' '/Powered:/{print $2; exit}'
}

bt_connected_name() {
    local _ mac name
    while read -r _ mac name; do
        [[ -z "$mac" ]] && continue
        if bluetoothctl info "$mac" 2>/dev/null | grep -q '^[[:space:]]*Connected: yes'; then
            printf '%s\n' "${name:-$mac}"
            return 0
        fi
    done < <(bluetoothctl devices 2>/dev/null)
}

# --- Status for the bar -----------------------------------------------------
if [[ ${1:-} == --status ]]; then
    if [[ "$(bt_powered)" != "yes" ]]; then
        echo "BTH OFF"
        exit 0
    fi
    name=$(bt_connected_name)
    if [[ -n "$name" ]]; then
        esc=${name//&/\&amp;}
        esc=${esc//</\&lt;}
        esc=${esc//>/\&gt;}
        echo "<span color=\"#7aa2f7\">BTH $esc</span>"
    else
        echo "BT: On"
    fi
    exit 0
fi

# --- Right-click: toggle radio without opening the menu ---------------------
if [[ ${1:-} == --toggle ]]; then
    if [[ "$(bt_powered)" == "yes" ]]; then
        bluetoothctl power off >/dev/null 2>&1
    else
        bluetoothctl power on >/dev/null 2>&1
    fi
    exit 0
fi

# --- Fsel Helper Functions --------------------------------------------------
# fsel renders its TUI on stderr, so do not redirect stderr to /dev/null.
fsel_select() {
    "$FSEL_BIN" --dmenu --only-match || true
}

show_message() {
    printf '%s\n' "$1" | fsel_select >/dev/null
}

# All known devices as "Name (state) | MAC" rows.
all_device_rows() {
    local _ mac name info suffix
    while read -r _ mac name; do
        [[ -z "$mac" ]] && continue
        info=$(bluetoothctl info "$mac" 2>/dev/null)
        suffix=""
        if grep -q '^[[:space:]]*Connected: yes' <<<"$info"; then
            suffix=" (connected)"
        elif grep -q '^[[:space:]]*Paired: yes' <<<"$info"; then
            suffix=" (paired)"
        fi
        printf '%s%s | %s\n' "${name:-$mac}" "$suffix" "$mac"
    done < <(bluetoothctl devices 2>/dev/null)
}

# Pick one device; prints its MAC (empty on cancel).
pick_device() {
    local filter=${1:-all} rows selection
    case "$filter" in
        connected) rows=$(all_device_rows | grep -F '(connected)') ;;
        *)         rows=$(all_device_rows) ;;
    esac

    if [[ -z "$rows" ]]; then
        show_message "   No devices found"
        return 0
    fi

    selection=$(printf '%s\n' "$rows" | fsel_select)
    [[ -n "$selection" ]] && printf '%s\n' "${selection##* | }"
}

confirm() {
    local ans
    ans=$(printf '%s\n' "Yes" "No" | fsel_select)
    [[ "$ans" == "Yes" ]]
}

connect_device() {
    local mac=$1
    if ! bluetoothctl info "$mac" 2>/dev/null | grep -q '^[[:space:]]*Paired: yes'; then
        bluetoothctl --timeout 25 pair "$mac" >/dev/null 2>&1 || true
    fi
    bluetoothctl trust "$mac" >/dev/null 2>&1 || true
    nohup bluetoothctl connect "$mac" </dev/null >/dev/null 2>&1 &
}

# --- Main Menu --------------------------------------------------------------
if [[ "$(bt_powered)" != "yes" ]]; then
    power_label=$'\U000F0425 Turn Bluetooth on'
else
    power_label=$'\U000F0425 Turn Bluetooth off'
fi

action=$(printf '%s\n' \
    $'\U000F00B1 Connect / Pair' \
    $'\U000F00B2 Disconnect' \
    $'\U000F0349 Scan' \
    $'\U000F01B4 Remove device' \
    "$power_label" | fsel_select)

case "$action" in
    *"Connect / Pair"*)
        if [[ "$(bt_powered)" != "yes" ]]; then
            show_message "   Bluetooth is off"
            exit 0
        fi
        mac=$(pick_device all)
        [[ -n "$mac" ]] && connect_device "$mac"
        ;;
    *"Disconnect"*)
        mac=$(pick_device connected)
        if [[ -z "$mac" ]]; then
            show_message "   No connected devices"
        else
            nohup bluetoothctl disconnect "$mac" </dev/null >/dev/null 2>&1 &
        fi
        ;;
    *"Scan"*)
        if [[ "$(bt_powered)" != "yes" ]]; then
            show_message "   Bluetooth is off"
            exit 0
        fi
        bluetoothctl --timeout "$BT_SCAN_SECONDS" scan on >/dev/null 2>&1 || true
        mac=$(pick_device all)
        [[ -n "$mac" ]] && connect_device "$mac"
        ;;
    *"Remove device"*)
        mac=$(pick_device all)
        if [[ -z "$mac" ]]; then
            show_message "   No devices to remove"
        elif confirm; then
            bluetoothctl remove "$mac" >/dev/null 2>&1 || true
        fi
        ;;
    *"Turn Bluetooth off"*)
        bluetoothctl power off >/dev/null 2>&1
        ;;
    *"Turn Bluetooth on"*)
        bluetoothctl power on >/dev/null 2>&1
        ;;
esac
