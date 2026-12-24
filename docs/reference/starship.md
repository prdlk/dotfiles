# Starship

The prompt for fish, bash and zsh.

| Source | Target |
| --- | --- |
| `.chezmoitemplates/starship` | the body of both configs |
| `dot_config/starship.toml.tmpl` | `~/.config/starship.toml` (rendered): local shells |
| `dot_config/starship-ssh.toml.tmpl` | `~/.config/starship-ssh.toml` (rendered): shells over ssh |

Both files are the same prompt in different colors. The ssh one takes the accent of the machine from [`.chezmoitemplates/host-accent`](data.md#useryaml), and its plate and muted shades from `.chezmoitemplates/host-mix`.

## Shell integration

Each shell sets `STARSHIP_CONFIG=~/.config/starship-ssh.toml` when `$SSH_CONNECTION` is set, before `starship init`. A tmux server started over ssh passes `SSH_CONNECTION` to its panes, so they get the ssh prompt; this is the same rule `host-accent --tmux` uses for the tab colors.

| Shell | Init | Transient prompt |
| --- | --- | --- |
| fish | `starship init fish --print-full-init` through the [init cache](fish.md#init-cache) | `enable_transience`: `starship module character` (left), `starship module time` (right) |
| bash | `eval "$(starship init bash)"` | None |
| zsh | `eval "$(starship init zsh)"` | `starship prompt --profile transient` / `transient_right` from a `line-finish` hook. Profiles, because only `starship prompt` wraps colors in `%{…%}` for zsh. |

zsh also gets the `∙` continuation prompt (`PROMPT2`).

## Format

```toml
format = """
[⟦Ue0b6⟧](fg:<seg>)\
$os\
$username\
$hostname\
[ ](bg:prev_bg)\
$git_branch\
$git_state\
$git_status\
[⟦Ue0b4⟧ ](fg:prev_bg)\
$directory\
$cmd_duration\
$python\
$character"""

right_format = """$time"""
```

One line. The os, user@host and git segments are powerline segments, styled after starship's [catppuccin-powerline](https://starship.rs/presets/catppuccin-powerline) preset: a rounded left cap, an arrow into the git segment, and a rounded right cap. The arrow and the right cap use `prev_bg`, so outside a repository the right cap closes the os segment and the git segment is not drawn. The other modules are plain text after the segments.

| Module | Format | Note |
| --- | --- | --- |
| `os` | `[$symbol]($style)` | `disabled = false`. The preset's Nerd Font symbols, without the trailing space. `os_info` reports Omarchy as plain `Linux`, so on Arch-like systems (`arch` in `osRelease` `id` or `idLike`) `Linux` gets the Arch symbol. |
| `username` | `[ $user]($style)` | Local: only as root, bold. Over ssh: `show_always`. |
| `hostname` | `[@$hostname]($style)` | Over ssh only (`ssh_only = false` in the ssh file, `disabled` in the local one) |
| `git_branch` | `[⟦Ue0b0⟧](fg:prev_bg bg:<plate>)[ $symbol $branch ](…)` | Symbol ⟦Uf418⟧ |
| `git_state` | `[\($state( $progress_current/$progress_total)\) ](…)` | For example `(REBASING 2/5)` |
| `git_status` | `[($all_status$ahead_behind )](…)` | Starship's default symbols, as in the preset: `!` modified, `?` untracked, `+` staged, `=` conflicted, `⇡`/`⇣` ahead/behind |
| `directory` | default | |
| `cmd_duration` | `[$duration]($style) ` | Default threshold |
| `python` | `[$virtualenv]($style) ` | Empty `detect_extensions` and `detect_files`: shows only an active virtualenv |
| `time` | `[$time]($style)` | `disabled = false`, `time_format = '%-I:%M %p'` |
| `character` | default | `❯` OK and failed, `❮` in fish vi normal mode |

## Colors

| Role | Local (`starship.toml`) | Over ssh (`starship-ssh.toml`) |
| --- | --- | --- |
| os + user@host segment | `bg:blue fg:black` | `bg:<accent> fg:#16181a` |
| git segment | `bg:bright-black fg:blue` | `bg:<plate> fg:<accent>` |
| `directory`, `❯` OK | `blue`, `purple` | `<accent>` |
| `❯` failed | `red` | `red` |
| `❮` vi normal, `cmd_duration` | `green`, `yellow` | `<muted>` |
| `python`, `time` | `bright-black` | `<muted>` |

- **Local:** there is no `palette`. Every style is an ANSI color name, so the terminal palette sets the colors and a theme switch recolors the prompt. `black` is the terminal background in cyberdream and in every Omarchy theme (the Ghostty template maps `palette = 0` to `background`), so the segment text has the background color on dark and light themes. For the values per theme, see [Theme](theme.md#ansi-colors).
- **Over ssh:** `<accent>` is the host's accent from `hosts` in [`user.yaml`](data.md#useryaml), the color of its Ghostty ssh window and remote tmux tabs. `<plate>` is the accent mixed 20% into `#16181a`, the same value as its tmux tab plate. `<muted>` is the accent mixed 60%. For david (`#17c2ff`) these are `#163a48` and `#177ea3`.
