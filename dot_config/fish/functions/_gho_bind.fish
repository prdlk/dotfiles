function _gho_bind --description 'ctrl-o: gho (pick ghq-repos), then redraw the prompt in the right place'
    set -l before $PWD
    gho
    # The picker puts the cursor back on the prompt line when it closes. After
    # a cd (clear + onefetch), put the prompt below onefetch's output instead.
    if test "$PWD" != "$before"
        printf '\n' >/dev/tty
    end
    commandline -f repaint
end
