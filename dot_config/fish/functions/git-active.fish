function git-active --description 'Remote origins of the git repos under $HOME with the most of my commits lately'
    argparse h/help 'd/days=!_validate_int --min 1' 'n/limit=!_validate_int --min 1' c/count -- $argv; or return
    if set -q _flag_help
        echo 'usage: git-active [-d DAYS (30)] [-n LIMIT (20)] [-c]'
        echo 'Origins of the repos under $HOME, most commits by you (user.name or user.email,'
        echo 'all branches, no merges) in the last DAYS first. -c prefixes each with its count.'
        return
    end
    set -l days (set -q _flag_days; and echo $_flag_days; or echo 30)
    set -l limit (set -q _flag_limit; and echo $_flag_limit; or echo 20)

    # Per repo, in fd's threads: its own identity (local or global config), the count, origin.
    # No braces in the script: fd -x would read them as placeholders.
    set -l script '
r="$1"; e=$(git -C "$r" config user.email); n=$(git -C "$r" config user.name)
[ -n "$e$n" ] || exit 0
set -- --since="$2 days ago"
[ -n "$e" ] && set -- "$@" --author="$e"
[ -n "$n" ] && set -- "$@" --author="$n"
c=$(git -C "$r" rev-list --count --all --no-merges -F "$@" 2>/dev/null) || exit 0
[ "$c" -gt 0 ] || exit 0
o=$(git -C "$r" remote get-url origin 2>/dev/null) || exit 0
printf "%s\t%s\n" "$c" "$o"'

    # Clones of one repo (worktrees, copies; https or ssh, with or without .git) count once,
    # at their highest.
    fd --hidden --no-ignore --prune --glob .git \
        --exclude .cache --exclude node_modules --exclude .local/share/Trash --exclude .local/share/mise \
        --exclude .rustup --exclude .cargo --exclude go/pkg --exclude Library \
        . $HOME -x sh -c $script sh '{//}' $days 2>/dev/null |
        sort -t \t -k1,1nr |
        awk -F '\t' '{ k = $2; sub(/^[a-z+]+:\/\//, "", k); sub(/^[^@\/]*@/, "", k); sub(/:/, "/", k); sub(/\/$/, "", k); sub(/\.git$/, "", k) } !seen[k]++' |
        head -n $limit |
        if set -q _flag_count
            cat
        else
            cut -f2
        end
end
