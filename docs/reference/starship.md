# Starship

The prompt for fish, bash and zsh.

| Source | Target |
| --- | --- |
| `dot_config/starship.toml.tmpl` | `~/.config/starship.toml` (rendered) |

The template renders one value: the accent of this machine from [`.chezmoitemplates/host-accent`](data.md#useryaml).

## Shell integration

| Shell | Init | Transient prompt |
| --- | --- | --- |
| fish | `starship init fish --print-full-init` through the [init cache](fish.md#init-cache) | `enable_transience`: `starship module character` (left), `starship module time` (right) |
| bash | `eval "$(starship init bash)"` | None |
| zsh | `eval "$(starship init zsh)"` | `starship prompt --profile transient` / `transient_right` from a `line-finish` hook. Profiles, because only `starship prompt` wraps colors in `%{…%}` for zsh. |

zsh also gets the `∙` continuation prompt (`PROMPT2`).

## Format

```toml
format = """
$username\
$hostname\
$directory\
$git_branch\
$git_state\
$git_status\
$cmd_duration\
$python\
$character"""

right_format = """$time"""
```

One line, and only these modules.

| Module | Format | Style | Note |
| --- | --- | --- | --- |
| `username`, `hostname` | default | `bold <accent>` | Only over SSH or as root |
| `directory` | default | `blue` | |
| `git_branch` | `[$branch]($style)` | `bright-black` | Name only |
| `git_state` | `\([$state( $progress_current/$progress_total)]($style)\) ` | `bright-black` | For example `(REBASING 2/5)` |
| `git_status` | `[[(*$conflicted$untracked$modified$staged$renamed$deleted)](red) ($ahead_behind$stashed)]($style)` | `cyan` | The six state symbols are zero-width spaces, so a dirty tree shows one red `*`. `stashed` is `≡`. |
| `cmd_duration` | `[$duration]($style) ` | `yellow` | Default threshold |
| `python` | `[$virtualenv]($style) ` | `bright-black` | Empty `detect_extensions` and `detect_files`: shows only an active virtualenv |
| `time` | `[$time]($style)` | `bright-black` | `disabled = false`, `time_format = '%-I:%M %p'` |
| `character` | default | | Below |

## Prompt character

| State | Symbol |
| --- | --- |
| Last command OK | `❯` in `purple` |
| Last command failed | `❯` in `red` |
| fish vi normal mode | `❮` in `green` |

## Colors

There is no `palette`. Every style except the host accent is an ANSI color name, so the terminal palette sets the colors. For the values per theme, see [Theme](theme.md#ansi-colors).
