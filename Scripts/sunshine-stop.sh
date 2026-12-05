#!/run/current-system/sw/bin/bash

set -euo pipefail

MONITOR="MOONLIGHT"

# Restore physical monitors first
hyprctl reload

# Wait for physical monitors to initialize
for i in {1..20}; do
    if hyprctl monitors -j | jq -e \
        'any(.[]; .name == "DP-1")' >/dev/null; then
        break
    fi
    sleep 0.25
done

# Verify physical monitor is available
if ! hyprctl monitors -j | jq -e \
    'any(.[]; .name == "DP-1")' >/dev/null; then

    echo "Physical monitor unavailable."
    echo "Keeping virtual monitor for safety."
    exit 1
fi

# Remove virtual monitor
if hyprctl monitors -j | jq -e \
    --arg name "$MONITOR" \
    'any(.[]; .name == $name)' >/dev/null; then

    hyprctl output remove "$MONITOR"
fi

echo "Physical monitors restored."