# pnpmfw: link a sibling workspace package (workspace:^)
function pnpmfw -d "pnpm add --workspace sibling package"
    set -l pkg (__pnpm_pick_pkg); or return
    set -l dep (__pnpm_pick_pkg); or return
    pnpm --filter $pkg add $dep --workspace
end
