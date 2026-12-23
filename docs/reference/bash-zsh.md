# bash and zsh

The bash and zsh configs. They share the aliases, the starship prompt, atuin history, the picker keys and the cd-style functions with fish.

| Source | Target |
| --- | --- |
| `dot_bashrc` | `~/.bashrc` |
| `dot_zshrc` | `~/.zshrc` |
| `dot_config/bash/keybinds.bash` | `~/.config/bash/keybinds.bash` |
| `dot_config/zsh/keybinds.zsh` | `~/.config/zsh/keybinds.zsh` |
| `dot_config/shell/aliases.sh.tmpl` | `~/.config/shell/aliases.sh` (rendered) |
| `dot_config/bash/functions/*.bash` | `~/.config/bash/functions/` |
| `dot_config/zsh/functions/*.zsh` | `~/.config/zsh/functions/` |

The repo does not install zsh. `~/.zshrc` serves the zsh of macOS or a zsh that you install. `zsh-syntax-highlighting` and `suvadu` are used only if present.

## ~/.bashrc

Interactive shells only. In order:

1. PATH: `~/.local/bin` (if missing), `~/.cargo/env`, `brew shellenv` (if Homebrew exists), `mise activate bash` (if mise exists). `GHQ_ROOT` and `CODE_ROOT` = `~/Code`.
2. Go: `GOPATH=~/.local/share/go`, `GOBIN=$GOPATH/bin` on `PATH`. `~/.config/go/env` (from `dot_config/go/env.tmpl`) has the same values for `go` outside a shell.
3. Android SDK: `ANDROID_HOME`, `ANDROID_SDK_ROOT` = `~/.local/share/android-sdk`, its tool directories first on `PATH`. `JAVA_HOME` = JDK 17 if installed. `PI_BASH_NO_CI=1`. `GITHUB_TOKEN` from `gh auth token` if not set. The variables in `~/.config/free-router/env` if that file exists.
4. Sources `~/.config/shell/aliases.sh`.
5. Sources every `~/.config/bash/functions/*.bash`.
6. `eval "$(starship init bash)"` if starship exists, after pointing `STARSHIP_CONFIG` at `~/.config/starship-ssh.toml` when `SSH_CONNECTION` is set ([Starship](starship.md#shell-integration)).
7. `FZF_CTRL_T_OPTS` and `FZF_ALT_C_OPTS` (as in [fish](fish.md#10-envfish)), `eval "$(fzf --bash)"`, then sources `keybinds.bash`.
8. Sources `~/.atuin/bin/env` (puts `~/.atuin/bin` on `PATH`) if it exists, then `eval "$(atuin init bash)"` if atuin exists.

## ~/.zshrc

1. History: `HISTFILE=~/.zsh_history`, `HISTSIZE=10000`, `SAVEHIST=10000`, `setopt SHARE_HISTORY HIST_IGNORE_DUPS`.
2. `autoload -Uz compinit && compinit`.
3. The PATH, Go, Android, `GITHUB_TOKEN` and free-router blocks of `.bashrc`.
4. Sources `~/.config/shell/aliases.sh`, every `~/.config/zsh/functions/*.zsh`, and `keybinds.zsh`.
5. `eval "$(suv init zsh)"` if suvadu exists.
6. Starship: `STARSHIP_CONFIG=~/.config/starship-ssh.toml` when `SSH_CONNECTION` is set, `eval "$(starship init zsh)"`, `ZLE_RPROMPT_INDENT=0`, and a transient prompt. A `line-finish` hook changes `PROMPT`/`RPROMPT` to the `transient` and `transient_right` starship profiles; a `precmd` hook restores them.
7. Window title (`precmd`): `%~`, with the first 10 characters of the hostname over SSH. In tmux it also sets the window name (`ESC k`).
8. fzf options as in bash, then `source <(fzf --zsh)`.
9. The first `zsh-syntax-highlighting.zsh` in `/usr/share/zsh/plugins/zsh-syntax-highlighting/`, `/usr/share/zsh-syntax-highlighting/` or `$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/`.
10. Sources `~/.atuin/bin/env` if it exists, then `eval "$(atuin init zsh)"`. This comes after syntax highlighting, although a comment says that highlighting must be last.

## Key binding mechanics

The keys are in [Shell key bindings](keybindings.md). This section gives the implementation.

zsh:

- `unsetopt flow_control` frees <kbd>ctrl-q</kbd> and <kbd>ctrl-s</kbd>.
- The widget `_zle-run` is registered as `run-<cmd>` for `purple`, `clip-last`, `omp`, `yy` and `lazygit`. It runs `zle -I`, runs the command with the tty on stdin, then `zle reset-prompt`.
- Picker widgets: `git-files`, `gho-inline`, `pj-inline`, `pj-down` (`PJ_QUIET=1`). After a cd or a task with output, they do not reset the prompt, so the output stays.
- <kbd>down</kbd> is bound to `^[[B` and `^[OB`.
- <kbd>ctrl-c</kbd> is a `TRAPINT` function, because `bindkey '^C'` never fires. At the prompt it runs `zle .kill-buffer`, prints the clear sequence, and runs `zle .reset-prompt`. While a command runs, SIGINT works as usual.

bash:

- <kbd>ctrl-o</kbd> is the macro `\C-x1\C-x2\C-x3\C-x0`. `\C-x1` (`_kb_gho`) saves `READLINE_LINE`, runs `pick ghq-repos` and cds. `\C-x2` accepts the empty line, so bash prints a new prompt. `\C-x3` (`_kb_gho_show`) runs `clear` and `onefetch`. `\C-x0` (`_kb_restore`) puts the typed text back. On cancel, `\C-x2` and `\C-x3` become `redraw-current-line`.
- <kbd>down</kbd> (`\e[B`, `\eOB`) is the macro `\C-x4\C-x5`. `_kb_down` binds `\C-x5` to `history-search-forward` for a non-empty line, or runs `PJ_QUIET=1 _kb_pj`.
- <kbd>ctrl-e</kbd> runs `_kb_git_files`; <kbd>ctrl-p</kbd> runs `_kb_pj`.

## Functions

bash and zsh have the same function bodies.

| Function | Behavior |
| --- | --- |
| `c [dir]` | `clear` with no argument, `cd "$1"` with one |
| `cd [dir]` | No argument: `$HOME`. `-`: the previous directory. Else `builtin cd`, then `zoxide query -- "$1"`. Records the result with `zoxide add "$PWD"`; keeps the exit status of cd. |
| `clip-last` | Runs the previous history entry (`fc -ln -1 -1`) again, sends the output to `wl-copy` or `pbcopy`, and shows `notify-send -a shell` if available |
| `ghg <repo>` | `ghg-clone "$@"`, cd into the path, `clear && onefetch` |
| `ghn <org>/<name>` | `command ghn "$@"`, cd into the path |
| `gho` | `pick ghq-repos`, cd into the result, `clear`, `onefetch` in git repos |
| `yy [args]` | `yazi --cwd-file=<tmp>`, then cd to the directory in the file |
