# Shell key bindings

The keys at the shell prompt in fish, zsh and bash. For tmux keys, see [tmux](tmux.md#key-bindings). For keys in a picker, see [pick](pick.md#keys).

| Shell | Keymap | Defined in |
| --- | --- | --- |
| fish | vi (`fish_vi_key_bindings`); visual mode off (the `v` bind is erased) | `functions/fish_user_key_bindings.fish`, in insert and normal mode |
| zsh | emacs (`bindkey -e`, so `$EDITOR=nvim` does not select vi) | `~/.config/zsh/keybinds.zsh` |
| bash | readline emacs | `~/.config/bash/keybinds.bash` |

## Keys

| Key | fish | zsh | bash |
| --- | --- | --- | --- |
| <kbd>ctrl-o</kbd> | `gho`: pick a ghq repo or Obsidian vault ([`pick ghq-repos`](pick.md#ghq-repos)), cd into it | Same | Same |
| <kbd>ctrl-p</kbd> | `pj`: pick and run a project task ([`pick pj`](pick.md#pj)) | Same | Same |
| <kbd>down</kbd> | `pj` on an idle, empty prompt; else `down-or-search` | `pj` on an empty prompt; else `down-line-or-history` | `pj` on an empty prompt; else `history-search-forward` |
| <kbd>ctrl-e</kbd> | `nvim` | [`pick git-files`](pick.md#git-files): open files in nvim | Same as zsh |
| <kbd>ctrl-t</kbd> | fzf: insert picked files at the cursor | Same | Same |
| <kbd>alt-c</kbd> | fzf: cd into a picked directory | Same | Same |
| <kbd>ctrl-r</kbd> | atuin search | Same | Same |
| <kbd>up</kbd> | atuin search, every host and directory | Same | Same |
| <kbd>ctrl-a</kbd> | `atuin resume --filter-mode workspace`: pick a captured agent thread of this git repository (every thread outside one; <kbd>ctrl-r</kbd> cycles filters) and resume it ([atuin](atuin.md)) | [`omp-session`](scripts.md#omp-session) | — |
| <kbd>ctrl-n</kbd> | `omp`: a new session | Same | — |
| <kbd>right</kbd> | `omp` on an idle, empty prompt; else `forward-char` | — | — |
| <kbd>ctrl-f</kbd> | `yy`: yazi, then cd to its last directory | Same | — |
| <kbd>ctrl-g</kbd> | `lazygit` | Same | — |
| <kbd>ctrl-y</kbd> | `clip-last`: run the last command again and copy its output | Same | — |
| <kbd>ctrl-b</kbd> | `purple` (an external command, not in this repo) | Same | — |
| <kbd>ctrl-z</kbd> | One background job: `fg`. Several: [`pick jobs`](pick.md#jobs), then `fg` | — | — |
| <kbd>ctrl-w</kbd> | `atuin ai inline` (replaces word delete) | — | — |
| <kbd>?</kbd> | vi normal mode, empty line: `atuin ai inline --hook` | — | — |
| <kbd>ctrl-c</kbd> | Clear the line, the screen and kitty scrollback | Same (a `TRAPINT` function at the prompt) | — |
| <kbd>ctrl-q</kbd> | `exit` | Same | — |

atuin loads after fzf in every shell, so atuin keeps <kbd>ctrl-r</kbd>. While a job holds the terminal, <kbd>ctrl-z</kbd> is the tty suspend key, so in fish the key toggles suspend and resume.

## Keys that kitty takes

Under kitty, `kitty.conf` maps <kbd>ctrl-g</kbd>, <kbd>ctrl-y</kbd> and <kbd>ctrl-h/j/k/l</kbd>. These keys do not get to the shell there. See the desktop layer's [kitty page](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/kitty.md).

## Prompt marks

The prompt character is `❯` (purple; red after a failure). In fish vi normal mode it is `❮` (green). See [Starship](starship.md#prompt-character).
