# workmux

The workmux global config: one git worktree and one tmux session per agent.

| | |
| --- | --- |
| Source | `dot_config/workmux/config.yaml` |
| Target | `~/.config/workmux/config.yaml` (symlink) |
| Package | `workmux` in [`packages.mise`](data.md#packagesmise) |
| Controls | [Workmux palette](scripts.md#workmux-palette) (`prefix w`), dashboard (`prefix S`), sidebar (`prefix W`) |

## config.yaml

| Key | Value | Effect |
| --- | --- | --- |
| `nerdfont` | `true` | Nerd Font icons |
| `mode` | `session` | Each worktree is a tmux session |
| `window_prefix` | `"{project}/"` | Session names are `<repo>/<handle>` |
| `worktree_dir` | `~/Work/{project}` | Worktrees go to `~/Work/<repo>/<handle>` |
| `base_branch` | `auto` | New branches start from the main branch |
| `agent` | `omp` | `<agent>` runs omp; it gets `-p`/`-P`/`-e` prompts and names branches for `add -A` |
| `auto_name.system_prompt` | Rules | Branch names for `add -A`: kebab-case, 1–2 words (3 if necessary), 16 characters at most, the subject (not the method), no `feat/` prefix |
| `windows` | `nvim +OmpContinue`, `<agent>` below at 33% | Default layout of `workmux add`: nvim over omp. The nvim pane waits up to 5 s for `omp`, marks it `@pane-fixed`, and resizes it to 33%. |
| `layouts.shell` | One pane, no command | `workmux add -l shell <branch>`: the login shell only. The palette uses it. |
| `sidebar.width` | `"15%"` | Agent sidebar width |
| `status_format` | `false` | `tmux.conf` shows `#{@workmux_status}` |

A `.workmux.yaml` in a repo overrides these keys.

## Agent status

No omp extension reports status to workmux, so `@workmux_status` stays empty for omp agents. An agent that reports `working`, `waiting` or `done` (`workmux set-window-status`) gets the icon in that window option; waiting and done clear when the window gets focus.
