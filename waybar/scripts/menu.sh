#!/usr/bin/env bash
set -euo pipefail
export PATH="/run/current-system/sw/bin:$PATH"
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
choose() { wofi --dmenu --prompt "$1" --width 360 --height 320; }
confirm() {
    local reply
    reply="$(printf 'Cancel\nConfirm\n' | choose "$1?" || true)"
    [[ "$reply" == Confirm ]]
}
notify_error() {
    command -v notify-send >/dev/null && notify-send "Waybar" "$1" || true
}
profiles() {
    local options choice
    options="$(powerprofilesctl list 2>/dev/null | sed -nE 's/^[[:space:]]*\*?[[:space:]]*(performance|balanced|power-saver):.*/\1/p' || true)"
    if [[ -z "$options" ]]; then
        notify_error "No power profiles available. Check your power-profile service."
        return 0
    fi
    choice="$(printf '%s\n' "$options" | choose "Power profile" || true)"
    case "$choice" in
        performance|balanced|power-saver) powerprofilesctl set "$choice" || notify_error "Cannot set power profile";;
    esac
}
power() {
    local selection
    selection="$(printf '%s\n' 'Lock' 'Suspend' 'Hibernate' 'Suspend then hibernate' 'Power profiles' 'Log out' 'Reboot' 'Power off' | choose 'Power' || true)"
    case "$selection" in
        Lock)
            if [[ -f "$HOME/.config/quickshell/bin/qs-system-lock" ]] && bash "$HOME/.config/quickshell/bin/qs-system-lock"; then
                :
            elif command -v hyprlock >/dev/null; then
                hyprlock
            else
                notify_error "No working screen locker found"
            fi;;
        Suspend) confirm Suspend && systemctl suspend || true;;
        Hibernate) confirm Hibernate && systemctl hibernate || true;;
        'Suspend then hibernate') confirm 'Suspend then hibernate' && systemctl suspend-then-hibernate || true;;
        'Power profiles') profiles;;
        'Log out') confirm 'Log out' && hyprctl dispatch 'hl.dsp.exit()' || true;;
        Reboot) confirm Reboot && systemctl reboot || true;;
        'Power off') confirm 'Power off' && systemctl poweroff || true;;
    esac
}
display() {
    local device choice
    device="$(python3 "$ROOT/status.py" backlight-device || true)"
    if [[ -n "$device" ]]; then
        choice="$(printf '%s\n' 'Display information' '10%' '25%' '50%' '75%' '100%' | choose 'Display / brightness' || true)"
        case "$choice" in
            10%|25%|50%|75%|100%) brightnessctl -d "$device" set "$choice"; return;;
            'Display information') ;;
            *) return 0;;
        esac
    fi
    # Read only: don't interfere with Sunshine, monitor layout, or lid rules.
    hyprctl monitors -j | jq -r '.[] | "\(.name): \(.width)x\(.height) @ \(.refreshRate|floor)Hz · scale \(.scale)"' |
        choose 'Connected displays' >/dev/null || true
}
case "${1:-}" in
    power) power;;
    profiles) profiles;;
    display) display;;
    brightness-up|brightness-down)
        device="$(python3 "$ROOT/status.py" backlight-device || true)"
        [[ -n "$device" ]] || exit 0
        if [[ "$1" == brightness-up ]]; then brightnessctl -d "$device" set +5%
        else brightnessctl -d "$device" -n 1 set 5%-; fi;;
    *) exit 2;;
esac
