#!/run/current-system/sw/bin/bash

exec >> "$HOME/sunshine-stop.log" 2>&1

set -euxo pipefail

# Initialize environment
export PATH="/run/current-system/sw/bin:$PATH"
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

echo "Sunshine restoration started: $(date)"

# Locate the running Hyprland instance
if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    export HYPRLAND_INSTANCE_SIGNATURE="$(
        hyprctl instances -j | jq -er '.[0].instance'
    )"
fi

MONITOR="MOONLIGHT"

physical_monitors_ready() {
    hyprctl monitors -j | jq -e '
        map(.name) as $names |
        (["DP-1", "DP-2", "DP-3"] - $names | length) == 0
    ' >/dev/null
}

# Restore physical monitors
hyprctl reload

# Wait for physical monitors
for i in {1..40}; do
    if physical_monitors_ready; then
        break
    fi
    sleep 0.25
done

# Verify physical monitors before removing virtual monitor
if ! physical_monitors_ready; then
    echo "Not all physical monitors are available."
    echo "Keeping virtual monitor for safety."
    exit 1
fi

# Remove virtual monitor
if hyprctl monitors all -j | jq -e \
    --arg name "$MONITOR" \
    'any(.[]; .name == $name)' >/dev/null; then

    hyprctl output remove "$MONITOR"
fi

hyprctl monitors

echo "Physical monitors restored."
echo "Sunshine restoration completed: $(date)"