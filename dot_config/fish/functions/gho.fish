function gho --description 'pick a ghq repo / Obsidian vault (pick ghq-repos) + cd'
    set -l dir (pick ghq-repos); or return
    test -n "$dir"; or return 1
    cd $dir; or return
    clear
    if test -d .git
        onefetch
    end
end
