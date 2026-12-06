# pnpmfd: add devDependencies
function pnpmfd -d "pnpm add -D to a workspace package"
    set -l pkg (__pnpm_pick_pkg); or return
    gum spin --title "Adding (dev) $argv → $pkg" -- pnpm --filter $pkg add -D $argv
end
