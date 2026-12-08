# About init, apply and update

The setup uses three chezmoi commands and one script. Each one has a fixed job, and no command does the job of another.

| Command | Job | Never |
| --- | --- | --- |
| `chezmoi init` | Asks every question and writes `~/.config/chezmoi/chezmoi.toml`. Makes fish the login shell. | — |
| `chezmoi apply` | Installs missing tools, links the configs, clones missing externals | Asks a question, pulls, upgrades a package |
| `chezmoi update` | Pulls this repo, applies, pulls every external, then starts topgrade | — |
| `update` | `chezmoi update` for every layer, then topgrade once, then reloads tmux and Ghostty | — |

## Questions only at init

An apply that stops for a question is a problem: a long package install waits for a password, or a script in a container hangs. So every question is in `chezmoi init`: the master password, the Install choice, the Password store choice, configs in the way, and the sudo password. The apply runs from start to end without input. Without a terminal, init skips the questions it can skip, and `--promptChoice` and `--promptBool` answer the Install and Password store questions. The one exception is `chezmoi update` (and `update`): after the apply, it asks whether to start topgrade, since an upgrade is the one step you may want to put off. Without a terminal it does not ask.

The fish login shell step is also in init, not in an apply script. `chsh` needs a password and changes the user database. That is a one-time machine setup, not a config file. Init runs it every time, but the step does nothing when fish is already the login shell.

## No upgrades on apply

`chezmoi apply` must be safe to run at any time. If apply upgraded packages, a small config change could also bring a new major version of a tool. So apply only installs what is missing, and the `run_onchange_` scripts run only when their inputs change.

Upgrades come from `chezmoi update` and `update`, through topgrade. topgrade upgrades the system packages (`omarchy update`, pacman, apt or Homebrew) and the tool updaters (cargo, mise, gh extensions, …).

## Why topgrade runs in its own window

topgrade can take many minutes, and it asks for the sudo password at the start. If `chezmoi update` waited for it, the shell would be blocked. So [90-topgrade](../reference/chezmoi-scripts.md#90-topgrade) starts [`topgrade-window`](../reference/scripts.md#topgrade-window), which runs topgrade in a tmux window named `topgrade`, and returns at once. You switch to that window to type the password. The window shows the result and stays open until you press Enter. A failed topgrade step does not fail `chezmoi update`.

A 6-hour cooldown stops a second run soon after a run with no failures. topgrade has no such setting, so the launcher has it.

## Why update defers topgrade

`update` updates several layers, one after the other. If each `chezmoi update` started topgrade, topgrade would run several times in parallel. So `update` sets `UPDATE_DEFER_TOPGRADE=1`, and 90-topgrade does nothing. After the last layer, `update` starts topgrade once.

## Order inside one apply

1. `before_` scripts: replace externals in the way (and pull them under `chezmoi update`), restore replaced links, install system packages.
2. chezmoi writes files, links and externals.
3. `after_` scripts: tools, gh extensions, skills, caches, tmux plugins, link cleanup, and topgrade last.

The packages come first, so tools exist when their configs arrive. See [chezmoi scripts](../reference/chezmoi-scripts.md).
