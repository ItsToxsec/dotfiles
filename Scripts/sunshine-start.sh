#!/run/current-system/sw/bin/bash

exec >> "$HOME/sunshine-start.log" 2>&1

set -euxo pipefail

# Initialize environment
export PATH="/run/current-system/sw/bin:$PATH"
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

echo "Sunshine preparation started: $(date)"

# Locate the running Hyprland instance
if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    export HYPRLAND_INSTANCE_SIGNATURE="$(
        hyprctl instances -j | jq -er '.[0].instance'
    )"
fi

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

# Verify virtual monitor before disabling physical displays
if ! monitor_exists; then
    echo "Virtual monitor unavailable. Aborting."
    exit 1
fi

# Disable physical monitors
for monitor in DP-1 DP-2 DP-3; do
    hyprctl eval "hl.monitor({
        output = '$monitor',
        disabled = true
    })"
done

sleep 1

# Verify physical displays were disabled
hyprctl monitors -j | jq -e \
    --arg name "$MONITOR" \
    'length == 1 and .[0].name == $name' >/dev/null

trap - ERR

hyprctl monitors

echo "Moonlight streaming display ready."
echo "Sunshine preparation completed: $(date)"