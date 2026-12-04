function _omp_bind_right --description "right arrow: omp in this terminal on an idle empty prompt, else fish's forward-char"
    # Like _pj_bind_down for down: right keeps its job wherever it has one.
    #   - non-empty buffer  → cursor movement, accepting the autosuggestion at
    #                         the end of the line
    #   - paging mode       → tab-completion pager navigation (tab on an empty
    #                         line opens the pager with an empty buffer)
    #   - search mode       → history-search navigation
    # On an empty prompt fish shows no autosuggestion, so right would do
    # nothing there; it starts a new omp session in this terminal instead
    # (as ctrl-n does), and the prompt comes back when omp exits.
    set -l buf (commandline | string collect)
    if test -n "$buf"; or commandline --paging-mode; or commandline --search-mode
        commandline -f forward-char
        return
    end
    omp
    commandline -f repaint
end
