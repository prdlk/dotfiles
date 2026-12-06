# pnpmf: add deps to a selected package
# usage: pnpmf viem zod
function pnpmf -d "pnpm add to a workspace package (gum filter)"
    set -l pkg (__pnpm_pick_pkg); or return
    gum spin --title "Adding $argv → $pkg" -- pnpm --filter $pkg add $argv
end
