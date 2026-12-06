# Shared helper: pick a workspace package name via gum filter
function __pnpm_pick_pkg
    pnpm m ls --depth -1 --json 2>/dev/null \
        | jq -r '.[] | select(.name != null) | .name' \
        | gum filter --placeholder "Select package…" --height 12
end
