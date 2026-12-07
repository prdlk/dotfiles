# Pick a ghq repo / Obsidian vault (pick ghq-repos) + cd.
gho() {
    local dir
    dir=$(pick ghq-repos) || return
    [ -n "$dir" ] || return 1
    cd "$dir" || return
    clear
    if [ -d .git ]; then
        onefetch
    fi
}
