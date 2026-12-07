# About the shells

fish is the main interactive shell and the login shell. bash and zsh are set up so that they feel the same, because servers and other tools often start them.

## What the shells share

| Concern | fish | bash | zsh |
| --- | --- | --- | --- |
| Aliases | Rendered from `aliases.yaml` | Rendered from `aliases.yaml` | Same as bash |
| Prompt | starship, transient | starship | starship, transient |
| History | atuin | atuin | atuin (and suvadu, if installed) |
| Keymap | vi, plus custom keys | emacs, plus picker keys | emacs, plus ports of the fish keys |
| cd-style helpers | `functions/*.fish` | `~/.config/bash/functions/` | `~/.config/zsh/functions/` |

One YAML file renders the aliases for every shell, so an alias exists in all shells or in none (except the fish-only ones).

## Functions or scripts

A script runs as a child process. A child cannot change the working directory of its parent shell, and it cannot read the history in the memory of the parent. So a helper that must do one of these is a shell function. Each shell has its own copy: `cd`, `c`, `y`/`yy`, `ghg`, `ghn`, `gho`, `clip-last`.

Every other helper is a script in `~/.local/bin`, with one implementation for all shells. For `ghg` and `ghn`, a script does the work and prints a directory on stdout; the function only does the `cd`. The script for `ghg` is `ghg-clone`, because a cargo binary already uses the name `ghg`.

## Why fish is the login shell

tmux starts the login shell from the user database in every new pane. It does not use a fixed shell (see [tmux design](tmux.md#login-shell)). So `chsh` decides the shell of every tmux pane. `chezmoi init` makes fish the login shell (init [step 5](../reference/init.md#fish-login-shell)) and installs fish 4 where the OS has an older fish. The fish config needs 4.x.

## Startup speed

A new shell must not wait for other programs. The fish config avoids most subprocesses:

| Avoided | How |
| --- | --- |
| `starship init`, `atuin init`, `fzf --fish`, `zoxide init` | The [init cache](../reference/fish.md#init-cache) keeps their output in files |
| `atuin uuid` | `_atuin_uuid` makes the UUIDv7 in fish from the start time in `/proc` |
| `gh auth token` | A token cache in `$XDG_RUNTIME_DIR`, valid while gh's `hosts.yml` is unchanged |
| `ssh-add -l` | A `/proc` check for the agent; the key loads in the background |
| `mise activate` (twice) | One activation; a cached script when the environment is already active |
| `alias` | Plain function definitions (about 0.2 ms less per alias) |
| Loading every function | Autoload on first use |

What still runs: `mise hook-env` (2–8 ms), the default theme load (3 ms), and starship for the first prompt. A new terminal shows its first prompt in about 25 ms. `fish -c true` takes about 7 ms.
