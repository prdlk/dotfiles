# pnpmfr: remove deps
function pnpmfr -d "pnpm remove from a workspace package"
    set -l pkg (__pnpm_pick_pkg); or return
    pnpm --filter $pkg remove $argv
end
