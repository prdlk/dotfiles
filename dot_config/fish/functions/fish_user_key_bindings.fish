function fish_user_key_bindings
    # Vi mode is fish_key_bindings (config.fish): fish loads the vi preset
    # tables, then calls this function, so the binds below land on top.
    # No visual mode: `v` in normal mode (the only key that enters it) does
    # nothing.
    bind --preset -e -M default v

    # Vi mode types in `insert`; bind customs there AND in `default` (normal)
    # so the keys work regardless of mode.
    for mode in insert default
        # Keys owned by kitty.conf never reach fish and are NOT bound here:
        #   ctrl-g → lazygit overlay, ctrl-y → yazi vsplit,
        #   ctrl-h/j/k/l → vim-aware split nav (pass_keys.py).
        # ctrl-e: nvim. ctrl-o (gho), ctrl-p and down (pj) open fzf pickers
        # (~/.local/bin/pick) below the prompt — same keys in zsh and bash;
        # _gho_bind/_pj_bind put the prompt back in place (or below any
        # output) afterwards. ctrl-t and alt-c are fzf's own. ctrl-a:
        # `atuin resume`, pick a captured agent thread and resume it, opening
        # on this git repository's threads (workspace; every thread outside a
        # repository; ctrl-r cycles filters). zsh's ctrl-a still runs
        # omp-session.
        # ctrl-n: always a new omp session.
        bind -M $mode ctrl-e 'nvim; commandline -f repaint'
        bind -M $mode ctrl-b purple repaint
        bind -M $mode ctrl-y clip-last

        bind -M $mode ctrl-o _gho_bind
        bind -M $mode ctrl-p _pj_bind
        bind -M $mode ctrl-a 'atuin resume --filter-mode workspace; commandline -f repaint'
        bind -M $mode ctrl-n 'omp; commandline -f repaint'
        bind -M $mode ctrl-w 'atuin ai inline; commandline -f repaint'
        # ctrl-z at the prompt: fg the only background job, or pick one with
        # `pick jobs` when there are several (_jobs_bind).
        bind -M $mode ctrl-z _jobs_bind

        # Arrow keys: atuin owns up (bound from config.fish, survives the
        # fish_vi_key_bindings reset above because that only erases presets),
        # down opens pj's picker, right starts omp and left starts yazi in
        # this terminal — all only on an idle, empty prompt; see
        # _pj_bind_down, _omp_bind_right and _yazi_bind_left.
        bind -M $mode down _pj_bind_down
        bind -M $mode right _omp_bind_right
        bind -M $mode left _yazi_bind_left

        # ctrl-f: yazi (cd's to yazi's exit dir on quit).
        bind -M $mode ctrl-f 'yy; commandline -f repaint'
        bind -M $mode ctrl-g 'lazygit; commandline -f repaint'

        # ctrl-c routes through the clear wrapper (kitty scrollback + prompt
        # pinned to the bottom) AND wipes any text typed on the command line.
        bind -M $mode ctrl-c 'commandline -r ""; clear; commandline -f repaint'

        # ctrl-q mirrors ctrl-d's preset (`exit`) — quit the shell.
        bind -M $mode ctrl-q exit
    end
end
