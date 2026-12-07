# About the pickers

Every fuzzy picker in the setup is a subcommand of one script, [`pick`](../reference/pick.md). This page tells why.

## One script, one look

Every picker uses the same height, layout, preview position, colors and preview keys. You learn the keys once. `pick` passes these options on the command line, so `FZF_DEFAULT_OPTS` cannot change them. fzf's own <kbd>ctrl-t</kbd> and <kbd>alt-c</kbd> widgets are separate and keep fzf's defaults.

One script also means one implementation for fish, zsh, bash, yazi and the tmux palette. The shells only bind keys to it.

## Inline, below the prompt

The pickers open inline (`--height`), below the prompt, not on a full screen. The scrollback stays visible. When the picker closes, fzf clears its lines and puts the cursor back on the prompt line.

## Newest first

A list in alphabetical order puts the repo or file that you use today far down. So most sources go through [`mtime-sort`](../reference/scripts.md#mtime-sort), which puts the most recently changed items first (for repos: the last git activity). `--tiebreak=index` keeps that order among equal matches. You usually press Enter on the first or second row.

## Prompt redraw

A picker started from a key binding prints to the terminal while the line editor owns it. Each shell then has to put the prompt in the correct place:

- After a cancel, the prompt must stay where it was.
- After a cd, the prompt must go below the `onefetch` output.
- After a task with output, the output must stay above the new prompt.

So `pj` writes its state (`open`, `ran`, or nothing) to the file in `PJ_STATE`, and the key handlers read it. fish handlers (`_gho_bind`, `_pj_bind`) write cursor moves to `/dev/tty` before `commandline -f repaint`. zsh widgets choose between `zle reset-prompt` and `zle -I`. bash uses readline macros, because `bind -x` cannot redraw the prompt. The details are in [fish](../reference/fish.md#functions) and [bash and zsh](../reference/bash-zsh.md#key-binding-mechanics).

## Process tricks

Two pickers must hand work back to their parent:

- `pick jobs` runs as a child, so it cannot read the job table of the shell. `_jobs_bind` writes the table to a file first. Then it runs `fg` as a command line, not from inside the binding. Inside a binding, a resumed job got <kbd>ctrl-z</kbd> and <kbd>ctrl-c</kbd> as escape sequences instead of signals.
- `pick omp-sessions` must not start omp itself. If it did, the Python launcher would stay the foreground process, and tmux would name the window `python3`. So the picker writes the omp arguments to a file, and the launcher execs omp.
