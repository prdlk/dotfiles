# atuin

Shell history search for fish, bash and zsh, and the `atuin ai inline` command generator.

| Source | Target |
| --- | --- |
| `private_dot_atuin/private_config.toml` | `~/.atuin/config.toml` (real file, mode 0600) |
| `private_dot_atuin/themes/cyberdream.toml`, `cherry-blossom.toml` | `~/.atuin/themes/` (symlinks) |
| `private_dot_atuin/private_data/create_private_key.tmpl` | `~/.atuin/data/key` (mode 0600): the sync encryption key, from the [password store](ssh-and-gpg.md#password-store) entry `atuin/key` (`passRaw`), written only when missing (`create_`) |

`config.toml` is a `private_` file, so it is a copy. After you edit it in place, run `chezmoi re-add ~/.atuin/config.toml`.

atuin 18.26 reads `~/.atuin/config.toml` when it exists and ignores `~/.config/atuin/config.toml`; `.chezmoiremove` deletes that old copy.

The key is left out (`.chezmoiignore.tmpl`) where `~/.local/share/atuin` exists and `~/.atuin/data` does not: atuin keeps using that legacy data directory, with its own key and history, until `~/.atuin/data` exists, and writing the key would create it. It is also left out until [`pass-ready`](ssh-and-gpg.md#pass-ready) is `yes`. The session (sign-in) is not in the repo: run `atuin login` once per machine; the account password is in `pass` (`atuin`).

## Installation

[15-tools](chezmoi-scripts.md#15-tools) runs atuin's own installer on every OS when `~/.atuin/bin/atuin` is missing:

```sh
curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | ATUIN_NO_MODIFY_PATH=1 sh -s -- --non-interactive --only
```

`--non-interactive --only` installs the binary and skips `atuin setup` (no questions, no changes). `ATUIN_NO_MODIFY_PATH=1` keeps the installer out of the rc files, which are symlinks into this repo; fish (`conf.d/00-path.fish`), bash and zsh (`~/.atuin/bin/env`) and the tmux server put `~/.atuin/bin` on `PATH` themselves. topgrade upgrades it with `atuin update` (a custom command in `topgrade.toml`). Each shell runs `atuin init` only if `atuin` is on `PATH`.

The same script removes a package-manager atuin: `pacman -Rns atuin` on Arch, `brew uninstall atuin` on macOS, `mise unuse -g atuin` on Ubuntu.

> **Warning:** Keep one atuin binary. When a second, older copy is on `PATH`, it fails on the history database the newer daemon migrated: `migration 20260818000000 was previously applied but is missing in the resolved migrations`.

## Shell integration

| Shell | Where | What |
| --- | --- | --- |
| fish | `config.fish` | `atuin init fish` through the [init cache](fish.md#init-cache), after `_atuin_uuid` sets `ATUIN_SESSION`; `bind "?" _atuin_ai_question_mark` |
| fish | `fish_user_key_bindings.fish` | <kbd>ctrl-w</kbd>: `atuin ai inline` |
| bash | end of `~/.bashrc` | `eval "$(atuin init bash)"` |
| zsh | end of `~/.zshrc` | `eval "$(atuin init zsh)"` |

Keys: <kbd>ctrl-r</kbd> (search) and <kbd>up</kbd> (search across every host and directory) in all shells. See [Shell key bindings](keybindings.md).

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

`config.toml` is atuin 18.26's default file with these settings active (`atuin config check` finds no unknown keys):

| Key | Value | Effect |
| --- | --- | --- |
| `search_mode` | `"daemon-fuzzy"` | Fuzzy search through the daemon |
| `enter_accept` | `true` | Enter runs the picked command |
| `filter_mode_shell_up_key_binding` | `"global"` | <kbd>up</kbd> searches every host and directory |
| `style` | `"auto"` | Compact or full by terminal size |
| `inline_height_shell_up_key_binding` | `20` | <kbd>up</kbd> search takes 20 lines |
| `daemon.enabled`, `daemon.autostart` | `true`, `true` | atuin starts and manages its daemon |
| `pty_proxy.enabled` | `true` | `atuin pty-proxy` (output capture) |
| `theme.name` | `"cyberdream"` | `themes/cyberdream.toml` |
| `threads.enabled` | `true` | Captures agent conversations |
| `output.enabled` | `true` | Captures what commands print |
| `ai.enabled` | `true` | `atuin ai` |

Sync uses atuin's server (`https://api.atuin.sh`) with the defaults `auto_sync = true` and `sync_frequency = "5m"`.
