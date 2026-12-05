#!/run/current-system/sw/bin/bash

set -euo pipefail

MONITOR="MOONLIGHT"

WIDTH="${SUNSHINE_CLIENT_WIDTH:-1920}"
HEIGHT="${SUNSHINE_CLIENT_HEIGHT:-1080}"
FPS="${SUNSHINE_CLIENT_FPS:-120}"

monitor_exists() {
    hyprctl monitors -j | jq -e \
        --arg name "$MONITOR" \
        'any(.[]; .name == $name)' >/dev/null
}

# Restore physical monitors if setup fails
trap 'hyprctl reload' ERR

# Create virtual monitor
if ! monitor_exists; then
    hyprctl output create headless "$MONITOR"
fi

# Wait for monitor initialization
for i in {1..20}; do
    if monitor_exists; then
        break
    fi
    sleep 0.25
done

if ! monitor_exists; then
    echo "Failed to create virtual monitor."
    exit 1
fi

# Configure virtual monitor
hyprctl eval "hl.monitor({
    output = '$MONITOR',
    mode = '${WIDTH}x${HEIGHT}@${FPS}',
    position = '0x0',
    scale = 1,
    disabled = false
})"

sleep 2

# Disable physical monitors
for monitor in DP-1 DP-2 DP-3; do
    hyprctl eval "hl.monitor({
        output = '$monitor',
        disabled = true
    })"
done

sleep 1

trap - ERR

echo "Moonlight streaming display ready."