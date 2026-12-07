function _yazi_bind_left --description "left arrow: yazi in this terminal on an idle empty prompt, else fish's backward-char"
    # Mirror of _omp_bind_right: left keeps its job wherever it has one
    # (non-empty buffer, completion pager, history search). On an empty
    # prompt left would do nothing; it runs yy (yazi, then cd to the
    # directory yazi exited in) as ctrl-f does.
    set -l buf (commandline | string collect)
    if test -n "$buf"; or commandline --paging-mode; or commandline --search-mode
        commandline -f backward-char
        return
    end
    yy
    commandline -f repaint
end
