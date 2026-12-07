# atuin

Shell history search for fish, bash and zsh, and the `atuin ai inline` command generator.

| Source | Target |
| --- | --- |
| `dot_config/atuin/private_config.toml` | `~/.config/atuin/config.toml` (real file, mode 0600) |
| `dot_config/atuin/themes/cyberdream.toml`, `cherry-blossom.toml` | `~/.config/atuin/themes/` (symlinks) |

`config.toml` is a `private_` file, so it is a copy. After you edit it in place, run `chezmoi re-add ~/.config/atuin/config.toml`.

## Installation

`atuin` comes from [`packages.yaml`](data.md#packagesyaml). Each shell runs `atuin init` only if `atuin` is on `PATH`.

> **Warning:** Do not install atuin with its curl installer. An old standalone copy in `~/.atuin/bin` once fell behind the package. The daemon then migrated the history database, and the old binary failed with `migration 20260818000000 was previously applied but is missing in the resolved migrations`.

## Shell integration

| Shell | Where | What |
| --- | --- | --- |
| fish | `config.fish` | `atuin init fish` through the [init cache](fish.md#init-cache), after `_atuin_uuid` sets `ATUIN_SESSION`; `bind "?" _atuin_ai_question_mark` |
| fish | `fish_user_key_bindings.fish` | <kbd>ctrl-w</kbd>: `atuin ai inline` |
| bash | end of `~/.bashrc` | `eval "$(atuin init bash)"` |
| zsh | end of `~/.zshrc` | `eval "$(atuin init zsh)"` |

Keys: <kbd>ctrl-r</kbd> (search) and <kbd>up</kbd> (search in the history of the current directory) in all shells. In tmux, search opens in a popup (80% × 60%). See [Shell key bindings](keybindings.md).

## AI inline

atuin 18.21 removed `atuin ai init`. `config.fish` keeps a copy of the function that command printed, `_atuin_ai_question_mark`, and its binding.

- Empty buffer (or only `?`): it clears the line, prints OSC `133;C` to `/dev/tty`, and runs `atuin ai inline --hook` with stdout and stderr swapped. The result has a tag:

  | Prefix | Effect |
  | --- | --- |
  | `__atuin_ai_print__:` | Print the text, repaint |
  | `__atuin_ai_cancel__` | Repaint |
  | `__atuin_ai_execute__:` | Put the command on the line and run it |
  | `__atuin_ai_insert__:` | Put the command on the line for edit |
  | Other text | Put it on the line for edit |

- Buffer not empty: under vi bindings, nothing.

`bind "?"` has no `-M`, so it works in vi normal mode only. To ask for a command, press <kbd>Esc</kbd>, then <kbd>?</kbd> on an empty line. Or press <kbd>ctrl-w</kbd> in either mode (no `--hook`). bash and zsh have no AI key.

## Configuration

The settings that have an effect:

| Key | Value | Effect |
| --- | --- | --- |
| `filter_mode_shell_up_key_binding` | `"directory"` | <kbd>up</kbd> shows only the current directory |
| `dotfiles.enabled` | `true` | atuin dotfiles feature |
| `daemon.enabled`, `daemon.autostart` | `true`, `true` | atuin starts and manages its daemon |
| `pty_proxy.enabled` | `false` | No `atuin pty-proxy` |
| `theme.name` | `"cyberdream"` | `themes/cyberdream.toml` |
| `tmux.enabled` | `true` | Search in a tmux popup (tmux 3.2+) |
| `tmux.width` / `tmux.height` | `"80%"` / `"60%"` | Popup size |
| `ai.enabled` | `true` | `atuin ai` |

The repo has no sync server, key or session. atuin keeps its key and session in `~/.local/share/atuin`.

> **Warning:** Some keys are below the `[dotfiles]` header. TOML puts them in `[dotfiles]`, so atuin ignores them:
>
> | Key as written | Resolved |
> | --- | --- |
> | `search_mode = "daemon-fuzzy"` | `fuzzy` |
> | `enter_accept = true` | `false` |
> | `workspaces = true` | `false` |
> | `style = "auto"` | `compact` |
> | `inline_height_shell_up_key_binding = 20` | Unknown key |
> | `auto_sync = true`, `update_check = true` | `true` (the default) |
>
> `syntax_highlight = true` is under `[ai]`, not `[ui]`. To apply these settings, move the keys above `[dotfiles]`, and `syntax_highlight` into `[ui]`. `atuin config get --resolved` shows the result.
