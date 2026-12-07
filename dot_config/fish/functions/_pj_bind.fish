function _pj_bind --description 'ctrl-p / down: pj (pick pj), then redraw the prompt in the right place'
    # pj reports through $PJ_STATE: `open` = the picker opened (and put the
    # cursor back on the prompt line when it closed, cancelled or not); empty
    # = no task sources, nothing drawn, but fish's repaint after an external
    # command lands one line low, so step back up; `ran` = a task printed
    # output: new line, prompt below it.
    set -lx PJ_STATE (mktemp)
    if contains -- --quiet $argv
        set -lx PJ_QUIET 1
    end
    pj
    set -l state (cat $PJ_STATE)
    switch "$state"
        case ''
            printf '\033[A' >/dev/tty
        case ran
            printf '\n' >/dev/tty
    end
    rm -f $PJ_STATE
    commandline -f repaint
end
