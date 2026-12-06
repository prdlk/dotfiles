# pnpmfx: run a script in a selected package, script also picked via gum
function pnpmfx -d "pnpm run script in a workspace package"
    set -l pkg (__pnpm_pick_pkg); or return
    set -l dir (pnpm m ls --depth -1 --json | jq -r ".[] | select(.name == \"$pkg\") | .path")
    set -l script (jq -r '.scripts | keys[]' $dir/package.json | gum filter --placeholder "Script…"); or return
    pnpm --filter $pkg run $script
end
