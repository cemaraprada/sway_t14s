#!/usr/bin/env bash
# Wi-Fi menu for fuzzel (NetworkManager / nmcli).
# wifi             interactive menu (Super+W, or click the bar's network item)
# wifi --status    one-line status text for the bar

set -o pipefail

FUZZEL_BIN="${FUZZEL_BIN:-fuzzel}"

wifi_iface() {
    nmcli -t -f DEVICE,TYPE device status 2>/dev/null | awk -F: '$2 == "wifi" { print $1; exit }'
}

# --- Status for waybar / i3status-rust ---------------------------------------
if [[ ${1:-} == --status ]]; then
    iface=$(wifi_iface)
    if [[ -z "$iface" ]]; then
        echo "NET off"
        exit 0
    fi
    ssid=$(nmcli -t -f ACTIVE,SSID device wifi list ifname "$iface" 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')
    if [[ -n "$ssid" ]]; then
        esc=${ssid//&/\&amp;}
        esc=${esc//</\&lt;}
        esc=${esc//>/\&gt;}
        echo "<span color=\"#c0caf5\">NET $esc</span>"
    else
        echo "NET: offline"
    fi
    exit 0
fi

# --- Fuzzel helpers ----------------------------------------------------------
# Usage: fuzzel_select [fuzzel flags...] "row 1" "row 2" ...
fuzzel_select() {
    local flags=() rows=()
    while [[ $# -gt 0 && $1 == --* ]]; do
        flags+=("$1")
        shift
    done

    if (( $# == 0 )); then
        while IFS= read -r line; do
            rows+=("$line")
        done
        set -- "${rows[@]}"
    fi

    printf '%s\n' "$@" | "$FUZZEL_BIN" --dmenu --placeholder="" "${flags[@]}" 2>/dev/null || true
}

fuzzel_password() {
    "$FUZZEL_BIN" --dmenu --password --prompt-only --prompt="Password: " --placeholder="" </dev/null 2>/dev/null || true
}

show_message() {
    fuzzel_select --only-match --lines=1 "$1" >/dev/null
}

# --- Main logic --------------------------------------------------------------
iface=$(wifi_iface)
if [[ -z "$iface" ]]; then
    show_message "   No Wi-Fi device found"
    exit 0
fi

active=$(nmcli -t -f ACTIVE,SSID device wifi list ifname "$iface" 2>/dev/null | awk -F: '$1 == "yes" { print $2; exit }')

connect_to() {
    local ssid=$1 pass
    if nmcli -t -f NAME connection show 2>/dev/null | grep -Fxq -- "$ssid"; then
        nohup nmcli connection up id "$ssid" </dev/null >/dev/null 2>&1 &
        return 0
    fi
    pass=$(fuzzel_password)
    [[ -z "$pass" ]] && return 0
    nohup nmcli device wifi connect "$ssid" password "$pass" ifname "$iface" \
        </dev/null >/dev/null 2>&1 &
}

pick_network() {
    local rows rescan=()
    if [[ ${1:-} == --rescan ]]; then
        rescan=(--rescan auto)
    fi

    # Format columns nicely with spaces instead of tabs for fuzzel
    rows=$(nmcli -t -f SSID,SECURITY,SIGNAL device wifi list ifname "$iface" \
        "${rescan[@]}" 2>/dev/null | awk -F: '$1 != "" && !seen[$1]++ { printf "%s  (%s, %s%%)\n", $1, ($2 == "" ? "Open" : $2), $3 }')

    if [[ -z "$rows" ]]; then
        show_message "   No networks found"
        return 0
    fi

    local choice
    choice=$(printf '%s\n' "$rows" | fuzzel_select --prompt="Wi-Fi: ")
    # Strip the "  (Security, Signal%)" suffix to return only the SSID
    printf '%s' "${choice%  (*}"
}

connect_network() {
    local ssid
    ssid=$(pick_network --rescan)
    [[ -n "$ssid" ]] && connect_to "$ssid"
}

scan_networks() {
    local ssid
    nmcli device wifi rescan ifname "$iface" >/dev/null 2>&1 || true
    sleep 1
    ssid=$(pick_network)
    [[ -n "$ssid" ]] && connect_to "$ssid"
}

action=$(fuzzel_select --only-match --lines=3 --prompt="Action: " \
    "   Connect" \
    "   Disconnect" \
    "   Scan")

case "$action" in
    *Connect*)
        connect_network
        ;;
    *Disconnect*)
        if [[ -n "$active" ]]; then
            nohup nmcli device disconnect "$iface" </dev/null >/dev/null 2>&1 &
        else
            show_message "   Not connected"
        fi
        ;;
    *Scan*)
        scan_networks
        ;;
esac
