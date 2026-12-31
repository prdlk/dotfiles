# Scripts

The executables in `~/.local/bin`, from `dot_local/bin/`. The `executable_` prefix sets the executable bit, so `dot_local/bin/executable_pj` becomes `~/.local/bin/pj`. fish, bash and zsh put `~/.local/bin` on `PATH`, so every shell runs the same script.

The desktop layer has the desktop scripts (`cp-appid`, `free-router`, `kitty-day-save`, `omarchy-*`) and `chezmoi-desktop`. See [its Scripts page](https://prad.codes/os/envfiles/src/branch/main/docs/scripts.md).

| Script | Language | Summary |
| --- | --- | --- |
| [`ai`](#ai) | sh | Select an AI CLI with gum and start it |
| [`atuin-pick`](#atuin-pick) | python3 | atuin history picker for a split |
| [`dotsync`](#dotsync) | sh | Commit, rebase and push every config repo, then `update --apply` |
| [`fff`](#fff) | bash | File finder popup that hands the pick to the pane's app |
| [`ghg-clone`](#ghg-clone) | sh | `ghq get`, mirror setup, print the clone path |
| [`ghn`](#ghn) | sh | Make a private repo, clone it, print the path |
| [`ghostty-ssh`](#ghostty-ssh) | sh | Ghostty window on another host's tmux session, tinted with its accent |
| [`ghostty-tmux`](#ghostty-tmux) | bash | Ghostty's `command`: each window gets its own tmux session |
| [`ghqsync`](#ghqsync) | sh | Commit, rebase and push every ghq clone that you can push to |
| [`goliath`](#goliath) | sh | Shell or command on goliath over ssh |
| [`gop`](#gop) | sh | Open the web page of a repo |
| [`gtm`](#gtm) | bash | Migrate GitHub repos to a prad.codes (Gitea) org |
| [`hermes`](#hermes) | sh | Run hermes on goliath |
| [`host-accent`](#host-accent) | sh | Accent colors of a host |
| [`mtime-sort`](#mtime-sort) | sh + perl | Sort path lines, newest first |
| [`omniwm-mono-icons`](#omniwm-mono-icons) | sh + JXA | Greyscale app icons for the OmniWM bar (macOS) |
| [`omp-auth-save`](#omp-auth-save) | bash | Encrypt omp's database and credential key into the repo |
| [`omp-continue`](#omp-continue) | sh | nvim and `omp --continue` in tmux |
| [`omp-session`](#omp-session) | python3 | Resume or start omp for the current repo |
| [`pick`](#pick) | bash | The fzf pickers |
| [`pj`](#pj) | bash | Task runner for every task source of a project |
| [`pj-palette`](#pj-palette) | bash | Project Tasks palette source; background tasks; the omp popup |
| [`skills-sync`](#skills-sync) | sh | Sync agent skills with prdlk/skills |
| [`ssh-tmux`](#ssh-tmux) | sh | ssh to a host and attach to its tmux session |
| [`tagger`](#tagger) | python (uv) | Next semver tag, for lazygit |
| [`tmux-sessions`](#tmux-sessions) | bash | Sessions palette source |
| [`topgrade-run`](#topgrade-run) | sh | Run topgrade in this terminal, with a confirm and a cooldown |
| [`update`](#update) | sh | Update every chezmoi layer, then topgrade, then reload |
| [`workmux-palette`](#workmux-palette) | bash | Workmux palette source |
| [`yazi-nvim-open`](#yazi-nvim-open) | sh | yazi opener for the host Neovim |

## ai

`ai` shows `gum choose --header 'AI CLI'` with `claude`, `opencode`, `codex`, `hermes` and `fractal`, then `exec`s the choice. `claude` runs as `claude --dangerously-skip-permissions`. Esc or Ctrl-C exits 0. **Needs:** `gum`.

## atuin-pick

`atuin-pick` opens `atuin search -i --filter-mode directory`, then `exec`s an interactive `fish`. A picked command runs in the new fish through `-C` (`echo '❯ <cmd>'; <cmd>`), so aliases work and a `cd` stays. It sets `ATUIN_SESSION` from `atuin uuid` if unset. **Started by:** kitty <kbd>ctrl+shift+p</kbd>, the tmux palette **Shell History** item. **Needs:** `python3`, `atuin`, `fish`.

## dotsync

```sh
dotsync          # sync every repo, then update --apply
dotsync --list   # print the repos
```

**Repos:** the layer sources from `update --list`. Also their `git-repo` externals whose origin has the GitHub owner of prdlk/dotfiles or the Gitea org of os/envfiles. Third-party externals are skipped. Submodules sync first, deepest first.

**Per repo:**

1. Detached HEAD: skip.
2. Uncommitted changes: `gh commit --auto` ([gh-commit](https://github.com/prdlk/gh-commit)). Changes that stay uncommitted: skip.
3. No upstream: skip.
4. `git pull --rebase`. On a conflict, abort the rebase and keep the local commits.
5. `git push` when ahead.

Then `update --apply`. A skipped or failed repo goes to stderr and sets exit status 1. The name is not `sync`, because coreutils `sync` must stay reachable. **Needs:** `git`, `chezmoi`, `update`, `gh` with `prdlk/gh-commit`.

## fff

`fff [PANE]` opens [`pick files`](pick.md#files) in a full-width tmux popup (`popup-full.sh`), in the cwd of PANE (default: the current pane). <kbd>tab</kbd> marks several files. <kbd>enter</kbd> hands the picks to PANE's app, found among the foreground processes of the pane's tty (argv[0] or argv[1], by basename):

| App | Action |
| --- | --- |
| `nvim` | `nvim --server <socket> --remote-tab <absolute paths>`, so `:tab drop` as nvim's own file pickers. The socket is the pane's `@nvim-server` (set by the nvim config), else `$XDG_RUNTIME_DIR/nvim.<pid>.0` of nvim's `--embed` server process. |
| An agent from [`pick agents`](pick.md#agents) (omp, claude, codex, opencode, …) | Bracketed paste of `@path ` per file, relative to the cwd; `@'path'` when the path has a space, `@` or `"` |
| Anything else (a shell) | Bracketed paste of the paths, single-quoted when needed |

Nothing is submitted. Outside tmux, `fff` prints the picks. **Started by:** tmux `prefix f`, Ghostty and kitty-tmux <kbd>ctrl+shift+e</kbd>. **Needs:** tmux, `pick` (`fzf`, `fd`, `bat`), `nvim`.

## ghg-clone

`ghg-clone <repo>` runs `ghq get <repo>` (output to stderr), finds the clone path, runs `zoxide add` on it, and prints it. Input forms: `https://…`, `ssh://…`, `git@host:user/repo`, `host/user/repo`, `user/repo` (`github.com` added).

After the clone it sets up a prad.codes mirror, if none exists. It never fails the clone.

| Cloned from | Mirror | Skipped when |
| --- | --- | --- |
| `github.com/<owner>/<name>` | Pull mirror into a prad.codes org, every 8h (`gt repo migrate --mirror --mirror-interval 8h`, private if the GitHub repo is). `gum choose` selects the org; the default comes from the main language: Go → `go`, Python → `py`, Rust → `rs`, Dart → `dart`, TeX → `tex`, JS/TS/Astro/Svelte/Vue/HTML/CSS → `js`, Markdown/MDX → `md`, else `env`. | You are not a GitHub admin of the repo, or a prad.codes repo already pulls from it |
| `prad.codes/<org>/<name>` | Push mirror to `github.com/<you>/<name>`, on every push and every 8h. After `gum confirm`, it makes the GitHub repo if missing. | The repo is a pull mirror or has a push mirror |

Both mirrors keep your `gh` OAuth token in prad.codes. Without a terminal, there is no mirror. **Used by:** `ghg`, [`gtm`](#gtm). **Needs:** `ghq`; mirrors also need `gh`, `gt` (logged in with `gt auth login --host https://prad.codes`), `jq`, `gum`.

## ghn

```sh
ghn <org>/<repo-name>   # host is where <org> is
ghn <repo-name>         # select host and org with gum
ghn --orgs              # "<org><TAB><host>" for both hosts
```

Makes a private repo and clones it with ghq: on prad.codes with `gt repo create <org>/<name> --private`, or on github.com with `gh repo create <owner>/<name> --private`. If both hosts have `<org>`, `gum choose` asks. It prints the clone directory; the `ghn` function cds into it. **Needs:** `gum`, `ghq`, `gt`, `gh`.

## ghostty-ssh

```sh
ghostty-ssh HOST [SESSION]   # SESSION defaults to main
```

Writes `~/.cache/ghostty-ssh/<host>.conf` (`command` [`ssh-tmux`](#ssh-tmux) `HOST SESSION`, `title` HOST, `background` the host's glass from [`host-accent`](#host-accent), `class` `com.mitchellh.ghostty.ssh_<host>`) and runs `ghostty --config-file=` it; on macOS `open -na Ghostty --args --config-file=…`. The per-host app id gives each host its own Ghostty instance, so running it again opens another window; on Linux it first sends that instance `SIGUSR2`, so it reloads the rewritten file and a changed accent reaches every window. **Started by:** the Sessions palette ([`tmux-sessions`](#tmux-sessions) for an ssh host); on Omarchy, `SUPER + SHIFT + G` (`ghostty-ssh goliath`) and `SUPER + SHIFT + D` (`ghostty-ssh david`). See [Ghostty](ghostty.md#ssh-windows). **Needs:** `ghostty`, `ssh`, `ssh-tmux` and `host-accent` next to it in `~/.local/bin`.

## ghostty-tmux

```sh
ghostty-tmux
```

Ghostty's `command`: attaches the new window to the oldest detached tmux session (never `pj-palette`'s background `<session>:omp` ones), or starts a new one. Puts Homebrew, mise's shims, `~/.cargo/bin` and, first, `~/.local/bin` (the [tmux build with images](tmux.md#images)) on `PATH`, since Ghostty started from the desktop or the Dock runs no shell init; without tmux it opens the login shell. See [Ghostty](ghostty.md#sessions). **Needs:** `tmux`.

## ghqsync

```sh
ghqsync          # sync every repo
ghqsync --list   # print the repos
```

The [`dotsync`](#dotsync) sequence for each `ghq list -p` clone whose `origin` is `github.com/prdlk/*`, `github.com/wltbs/*`, `github.com/sonr-io/*` or on `prad.codes`. There is no apply at the end. **Needs:** `git`, `ghq`, `gh` with `prdlk/gh-commit`.

## goliath

```sh
goliath               # login shell on goliath
goliath <command…>    # remote command with a terminal (ssh -t)
```

`ssh goliath` (see [SSH](ssh-and-gpg.md#host-goliath)). A remote command runs as `env LANG=$LANG <command…>` (`C.UTF-8` if `LANG` is unset), so a remote tmux draws powerline glyphs. **Needs:** `ssh`.

## gop

```sh
gop                 # origin, else upstream, else the first remote
gop upstream        # a named remote
gop owner/repo      # github.com/owner/repo
gop <url>           # any https, ssh or scp remote URL
```

Changes the remote to `https://<host>/<owner>/<repo>` and opens it with `$BROWSER` (default `xdg-open`). It removes credentials and `.git`, removes the port of `ssh://` and `git://` remotes, and keeps the port and `http` of `http://` remotes. **Needs:** `git`, a browser.

## gtm

```sh
gtm                       # fzf multi-select from gh repo list
gtm <owner>/<repo>        # or a github.com URL
cd "$(gtm <owner>/<repo>)"
```

Migrates GitHub repos to a prad.codes org with `gt repo migrate`. gum selects the org and the options (wiki, issues, labels, pull-requests, releases, milestones, lfs, mirror). Issues, labels, pull requests, releases and milestones need `--service github` and do not work with mirror. Private repos stay private. Then it can clone the results with `ghg-clone`. With one clone, it prints the path on stdout. **Needs:** `gh`, `gt`, `gum`, `jq`, `fzf`.

## hermes

```sh
hermes [args…]        # ssh -t goliath hermes args…
hermes desktop|gui    # local desktop app against goliath
```

Sends every subcommand to goliath over `ssh -t`, with goliath's `~/.local/bin` on `PATH`. `desktop` and `gui` run the next `hermes` on `PATH` with `HERMES_DESKTOP_REMOTE_URL` set to goliath's Tailscale URL. chezmoi does not write this script on goliath. **Needs:** `ssh`.

## host-accent

```sh
host-accent HOST     # "ACCENT PLATE GLASS", for example #ffbd5e #453928 #372f24 (goliath)
host-accent --tmux   # in tmux.conf: tab accent when tmux starts over ssh
```

| Host | Accent |
| --- | --- |
| goliath | orange |
| david | aquamarine (`#17c2ff`, between cyberdream's blue `#5ea1ff` and cyan) |
| prad-codes (srv748236) | cyan |
| rsshub (srv933705) | green |
| srv669808 | yellow |
| srv751718 | purple |
| srv910053 | red |
| Other | A cyberdream accent that is not blue, by `cksum` of the short name |

PLATE is the accent mixed 20% into Hazy Peak's background `#1f1f1f` (the active tmux tab). GLASS is 14% (the Ghostty ssh window). `--tmux` does nothing without `$SSH_CONNECTION`; it uses `$TMUX_HOST_ACCENT` from [`ssh-tmux`](#ssh-tmux) if set. The script is rendered from `dot_local/bin/executable_host-accent.tmpl` with `hosts` in [`user.yaml`](data.md#useryaml). Add a host there. **Needs:** `cksum`.

## mtime-sort

`… | mtime-sort [--repo]` prints stdin lines newest first, by the mtime of the last tab-separated field. `--repo` uses `<path>/.git/index`. Lines with a missing path are removed. Equal times keep the input order. **Used by:** most pickers, `pj --list`. **Needs:** `perl`.

## omniwm-mono-icons

`omniwm-mono-icons [--force]` renders the greyscale app icons of the OmniWM bar ([OmniWM](omniwm.md#bar)). For each `["<bundle id>"] = "~/.config/omniwm/icons/<bundle id>.png"` entry under `workspaceBar.iconOverrides` in `~/.config/omniwm/settings.luau`, it finds the app with `mdfind`, follows a linked bundle to the real one (`/Applications/Safari.app`, whose icon would carry an alias badge), exports its icon through AppKit (`NSWorkspace iconForFile`, from JavaScript for Automation, so asset-catalog icons work too) as a TIFF, and writes the largest size at 256 px in greyscale with ImageMagick (`-colorspace Gray -sigmoidal-contrast 3x50%`, alpha kept). An icon is redrawn only when missing or older than its app, or with `--force`; an app that isn't installed is skipped. Prints `omniwm-mono-icons: N icon(s) in …` when it drew any. **Started by:** [47-omniwm-icons](chezmoi-scripts.md#47-omniwm-icons). macOS only (`.chezmoiignore.tmpl`). **Needs:** `magick`.

## omp-auth-save

Snapshots `~/.omp/agent/agent.db` (`sqlite3 -readonly … "VACUUM INTO …"`, consistent while omp writes), gzips it and encrypts it with `chezmoi encrypt` to `$(chezmoi source-path)/omp-agent.db.gz.age`. Then it encrypts `omp auth key` (the OS-keyring key that seals the database's encrypted rows) to `omp-credential-key.age`; without a key in the keyring it prints a warning and skips that file. A file whose decrypted content is already the same is left alone (`<name> unchanged`), so the key file does not change on every run. It writes the new snapshot's sha256 to `~/.omp/agent/agent.db.synced`, so [42-omp-auth](chezmoi-scripts.md#42-omp-auth) does not restore it on this machine, and prints `omp-auth-save: commit and push them`. The plaintext copies live in a temporary directory under `$XDG_RUNTIME_DIR` (else `$TMPDIR` or `/tmp`) and are removed on exit. Run it after `/login` or `/logout`. See [Sync omp credentials](../how-to/manage-secrets.md#sync-omp-credentials). **Needs:** `sqlite3`, `gzip`, `omp`, `chezmoi` with the age recipient.

## omp-continue

Runs `nvim +OmpContinue!` (`:OmpContinue` is in `~/.config/nvim/lua/config/omp_term.lua`). nvim restores the session of this worktree and branch. `omp --continue` opens in a pane below nvim (33%), and the omp pane is zoomed (`prefix z` unzooms). Outside tmux it starts a tmux session. **Started by:** running `omp-continue` (no key binding). **Needs:** tmux, `nvim` with the nvim external, `omp`.

## omp-session

| HEAD | Action |
| --- | --- |
| Default branch | Resumes the newest session if it changed less than 3 hours ago. Else opens [`pick omp-sessions`](pick.md#omp-sessions). No sessions: a new session. |
| Other branch | Resumes the newest session of the branch, or starts a new one |
| Detached | `pick omp-sessions` (a new session if there are none) |
| Not a git repo | `omp` |

| Command | Does |
| --- | --- |
| `omp-session --list` | `<age> <branch> <title>[ · <subdir>]<TAB><session file>`, newest first |
| `omp-session --preview FILE` | Title, time, cwd, and the text of every user and assistant message |
| `omp-session --resume FILE` | `exec omp --resume FILE` |
| `omp-session --new` | `exec omp` |

**Sessions:** every `*/*.jsonl` in `$PI_CODING_AGENT_DIR/sessions` (default `~/.omp/agent/sessions`) whose `cwd` is in the worktree. The age is the file mtime. **Branch:** the branch of HEAD when the file was last written, from the `git reflog`. The default branch is `origin/HEAD`, else `init.defaultBranch`, `main` or `master`. Under the picker, `--resume` and `--new` write the omp arguments as JSON to `OMP_SESSION_STATE`; the launcher then execs omp, so tmux names the window `omp`. **Started by:** zsh <kbd>ctrl-a</kbd>. **Needs:** `python3`, `git`, `omp`, `pick`.

## pick

`pick [ghq-repos | git-files | files | pj FILE [HEADER] | omp-sessions | jobs FILE | agents | obsidian | kitty-days]`. See [pick](pick.md).

## pj

`pj [extra args…]` finds every task source from `$PWD` up to the git toplevel (outside a repo: up to the first directory with tasks), then opens [`pick pj`](pick.md#pj).

| Source | Found in | Runner |
| --- | --- | --- |
| npm scripts | `package.json` | `<pm> run`; pm from `packageManager`, else the lockfile (`bun.lock[b]`, `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`), else `npm` |
| Make | `GNUmakefile`, `makefile`, `Makefile` | `make` (text parse, no `make -p`) |
| just | `justfile`, `.justfile`, `Justfile`, `JUSTFILE` | `just` |
| mise | `mise.toml`, `.mise.toml`, `mise/config.toml`, `.mise/config.toml`, `.config/mise/config.toml`, task dirs | `mise run` (no hidden or inherited tasks) |
| devbox | `devbox.json` `shell.scripts` | `devbox run` |
| poe | `[tool.poe.tasks]` | `poe`, else `uv run poe` |
| pdm | `[tool.pdm.scripts]` (not `_*`, `post_*`) | `pdm run` |
| rye | `[tool.rye.scripts]` | `rye run` |
| taskipy | `[tool.taskipy.tasks]` | `task`, else `uv run task` |
| hatch | `[tool.hatch.envs.<env>.scripts]` | `hatch run` |
| console scripts | `[tool.poetry.scripts]`, `[project.scripts]` | `poetry run`, else `uv run` |
| docker compose | `compose.yaml`, `compose.yml`, `docker-compose.yaml`, `docker-compose.yml` (needs `docker`) | `docker compose up`, `down`, `logs`; `lazydocker` when it is installed |

| Command | Does |
| --- | --- |
| `pj --list` | Records: display, kind, target, root, runner, manifest |
| `pj --preview KIND TARGET ROOT FILE` | The task body |
| `pj --run KIND TARGET ROOT RUNNER` | cd into the task directory and `exec` the runner |

- Extra arguments go to the task in `$PJ_EXTRA`, with `--` for `npm run`, `mise` and `devbox`.
- Tasks named `dev`, `start`, `serve`, `watch` (also `dev:web`) run in `openlogs` if it exists.
- `PJ_QUIET=1` hides the "no task sources found" error (exit 1 stays).
- `PJ_STATE=FILE`: `pj` writes `open` before the picker; `pj --run` writes `ran`. The file stays empty without task sources.

**Needs:** `bash`, `pick`, `mtime-sort`, `jq`, `python3` 3.11+, the runners.

## pj-palette

```sh
pj-palette
pj-palette --run KIND TARGET ROOT RUNNER
pj-palette --cmd ROOT CMD…
pj-palette --win SESSION NAME ROOT CMD…
pj-palette --bg NAME [ROOT CMD…]
pj-palette --omp
```

With no arguments, it prints the **Project Tasks** palette items as JSON for the active pane directory. The project root is the git toplevel, else the pane directory.

| Group | Items | Shown when |
| --- | --- | --- |
| Running | Live background task windows; every `<session>:omp` | One exists |
| Quick | `<pm> install` (`install`, `i`), `<pm> run dev` (`dev`) | `package.json` at the root |
| Quick | `uv sync` (`sync`), `uv run python` (`py`, `repl`) | `pyproject.toml` and `uv` |
| Quick | `make` (`m`, `build`) | A Makefile and `make` |
| Quick | `go run .`, `cargo run` | `go.mod` / `Cargo.toml` and the toolchain |
| Tasks: `compose` | `up` (background), `down`, `logs` (aliases `compose`, `docker`); `lazydocker` in a new window | A compose file and `docker` (from `pj --list`) |
| Tasks: `<tool>` | Every `pj --list` record | `pj` finds tasks |

| Mode | Behavior |
| --- | --- |
| One-off (`--run`, `--cmd`) | `split-window -v -f -l 25%` in the task directory. <kbd>ctrl-c</kbd> stops only the command. After exit, it shows `[exit N] enter or ctrl-c to close`. |
| Background (`--win`) | `<pm> run dev`, `docker compose up`, and pj tasks named `dev`, `start`, `serve`, `watch`, `preview` (or with one as a `:` part). A new window `bg:<task>:<n>` (`new-window -d`) with `@pj_bg_task` and `@pj_bg_root`. One copy per root and session. <kbd>ctrl-c</kbd> stops the task and closes the window. |
| omp (`--bg`) | tmux `prefix a`: omp in a detached session `<session>:omp` in a full-width popup. Key table `pj-app`: <kbd>ctrl-c</kbd> hides the popup, <kbd>ctrl-q</kbd> quits omp. `prefix a` in the popup hides it. |
| `--omp` | Items of the **omp** palette: this session's agent (or a start item), the agents of other sessions, a Quit item per session |

**Needs:** `pj`, `jq`, tmux.

## skillsync

```sh
skillsync                       # report, ask a group per missing skill, confirm, move
skillsync --check               # report only; exit 1 if a skill is missing or drifted
skillsync --yes --group <g>     # move every missing skill into plugins/<g>, without asking
skillsync --yes                 # what topgrade runs: report; missing skills stay (no group)
```

Rendered from `dot_local/bin/executable_skillsync.tmpl` with [`skills.yaml`](data.md#skillsyaml). It moves skills that exist only on this machine into the prdlk/skills repo; [`skills-sync`](#skills-sync) goes the other way and installs the repo's skills on this machine.

1. Works in `${GHQ_ROOT:-~/Code}/github.com/prdlk/skills`. Exits 1 if it is missing, not a git checkout, or has uncommitted changes (`gh commit` would include them), then `git pull --ff-only` (exit 1 if that fails). The groups are the plugin names in its `.claude-plugin/marketplace.json`; `--group` must be one of them.
2. Scans `~/.agents/skills`, `~/.claude/skills` and `~/.omp/agent/skills` in that order, or the colon-separated `SKILLSYNC_ROOTS`. A candidate is a real directory (symlinks are skipped) holding a `SKILL.md`. The first root holding a name wins. A later copy that is identical (`diff -r -q`) is listed next to it and finished with it in step 8; one that differs prints a warning with both paths and is left alone.
3. Prints each category with its count, compared to the checkout's `plugins/<group>/skills/<name>`:

| Category | Meaning | Action |
| --- | --- | --- |
| Missing | In no group | Moved into a group |
| Drifted | In the repo with different content (a local edit or an older install) | Reported only. For a skill in `.github/skill-sources.json` it notes that changes belong in `.github/skill-patches/<name>.patch` |
| Repo only | In one of `skills.yaml`'s groups, not in any root (no copy, no symlink) | Reported; `skills-sync` installs these |
| In other groups | In a group `skills.yaml` does not list | Counted only |

4. `--check` stops here: exit 1 if any skill is missing or drifted, else 0. With nothing missing, it exits 0.
5. A group for each missing skill: `--group`, else `gum choose` on the terminal (this machine's groups first). With `--yes` and no `--group`, or without a terminal, it prints that the skills need a group and exits 0. A group that `skills.yaml` does not list prints a warning: the moved skill leaves `~/.agents/skills` and `~/.claude/skills` at the next sync.
6. On a terminal without `--yes`, `gum confirm` asks (No exits 0).
7. For each missing skill whose `SKILL.md` frontmatter `name:` equals its directory name (others are skipped with a warning): `cp -RL` into `plugins/<group>/skills/<name>`, checked with `diff -r -q`.
8. `gh commit --auto --push` in the checkout. On failure it exits 1; the copies stay uncommitted in the checkout and the local originals are untouched.
9. After the push it removes each local original and its identical copies in later roots; one under `~/.omp/agent/skills` becomes a symlink to the skill's new directory in the checkout. Then it runs `skills-sync` to install the moved skills from the pushed repo, and prints a summary with counts.

**Needs:** `git`, `jq`, `gh` with the `gh commit` extension (prdlk/gh-commit), `gum` (or `--group`).

topgrade runs `skillsync --yes` as a pre-command, before every other step, wherever the checkout exists; a failure there warns and the upgrade continues ([topgrade](topgrade.md#pre-commands)).

## skills-sync

```sh
skills-sync          # sync
skills-sync --pull   # fast-forward the prdlk/skills checkout first
```

Rendered from `dot_local/bin/executable_skills-sync.tmpl` with [`skills.yaml`](data.md#skillsyaml). It installs the `skills.yaml` groups of the prdlk/skills repo on this machine; [`skillsync`](#skillsync) goes the other way and moves local-only skills into the repo.

1. Puts `~/.local/share/mise/shims` first on `PATH`. Without `npx` or `jq`, it prints a warning and exits 0.
2. `--pull`: `git pull --ff-only` in `${GHQ_ROOT:-~/Code}/github.com/prdlk/skills`. A diverged checkout stays, with a warning.
3. One-time migration: deletes skill directories that hold symlinks into the chezmoi source, a symlinked `~/.agents/.skill-lock.json`, and `~/.local/state/chezmoi/skills.txt`.
4. For each group: `skills add prdlk/skills/plugins/<group> -g -y -a universal claude-code --skill '*'`. The first failure exits 1 and removes nothing.
5. Reads the CLI's lock (`$XDG_STATE_HOME/skills/.skill-lock.json` when `XDG_STATE_HOME` is set, else `~/.agents/.skill-lock.json`). The CLI rewrites a skill's `updatedAt` on every install, so an entry not updated in step 4 is from another group or source. `skills remove -g -y` removes each such skill that is still on disk; a failure exits 1.
6. Without `omp`, it stops here. Otherwise it finds the omp marketplace whose `sourceUri` is `prdlk/skills` in `~/.omp/marketplaces.json` (`omp plugin marketplace add` when there is none, else `omp plugin marketplace update`).
7. For each group: `omp plugin install <group>@<marketplace>` when it is not installed; `omp plugin upgrade <group>@<marketplace>` when its install directory is missing or differs from the marketplace clone's `plugins/<group>`. Every other `@<marketplace>` plugin in user scope is uninstalled. A failure exits 1.

| Path | Contents |
| --- | --- |
| `~/.agents/skills/<name>/` | The skill files (`universal`) |
| `~/.claude/skills/<name>` | Symlink to `../../.agents/skills/<name>` |
| `~/.agents/.skill-lock.json` | The CLI install record (`$XDG_STATE_HOME/skills/` when that is set) |
| `~/.omp/plugins/cache/plugins/prdlk___<group>___0.0.0/` | The omp plugin of a group |

Skills that other packages install (on Omarchy: `omarchy`, `omarchy-app`, `diagnose-crash`, `terminal-browser`) are not in the lock, so the sync does not touch them. **Started by:** [25-skills](chezmoi-scripts.md#25-skills), topgrade (`--pull`). **Needs:** `npx`, `jq`, `git`; `omp` for the plugins.

## ssh-tmux

`ssh-tmux HOST [SESSION]` (default `main`) runs `ssh -t HOST env LANG=$LANG TMUX_HOST_ACCENT=... "PATH=$HOME/.local/bin:$PATH" tmux new-session -A -s SESSION` (`$HOME` and `$PATH` expanded on HOST, so its [tmux build with images](tmux.md#images) wins), then sets `@tab-active-fg` and `@tab-active-bg` to the [`host-accent`](#host-accent) of HOST. Ghostty ssh windows run it. With `TERM=xterm-ghostty` (straight in a Ghostty window, as those are) it first checks HOST for the `xterm-ghostty` terminfo, which macOS lacks (tmux there stops with "missing or unsuitable terminal"); if missing, it pipes `infocmp -x xterm-ghostty` to `tic -x -` on HOST (into `~/.terminfo`), and where that fails it connects with `TERM=xterm-256color`. Not `ghostty +ssh`: it appends its install script to the remote command, so with one the install never runs. **Needs:** `ssh`, `infocmp`; tmux and `tic` on the host.

## tagger

```sh
tagger menu [--remote origin]
tagger push TAG [--message MSG] [--remote origin] [--ref HEAD]
```

`menu` prints `VALUE<TAB>TAG<TAB>DESCRIPTION` per candidate semver tag, from the remote tags and the local tags (`custom` asks for a value). `push` checks the remote again, makes an annotated tag on REF (or uses an equal local tag), and pushes only `refs/tags/TAG`. **Used by:** lazygit <kbd>R</kbd> in files. **Needs:** `uv`, `git`.

## tmux-sessions

```sh
tmux-sessions
tmux-sessions --new QUERY
tmux-sessions --complete
```

With no arguments, it prints the **Sessions** palette items: the running sessions only. The current session and pj-palette sessions (`@pj_task`) are not listed. The last session comes first. Attached sessions are green. Enter runs `switch-client`.

`--new QUERY` is the palette's `query` item. The palette shows it when you type text. It does the first action that applies:

| Order | QUERY is | Action |
| --- | --- | --- |
| 1 | The name of a session | Switch to the session. |
| 2 | A directory path (`~` is expanded) | Open the session for the directory. |
| 3 | A ghq repo | Open the session for the repo. |
| 4 | A `zoxide query` match | Open the session for the directory. |
| 5 | A `Host` alias of `~/.ssh/config` (local tmux only) | Run `ghostty-ssh QUERY` in the background. |
| 6 | Any other text | Make the session QUERY in the tmux default directory. |

- The session for a directory has the basename of the directory, without dots. If this session exists, the script switches to it.
- A ghq repo matches in this order: the repo name is QUERY, the repo path ends in `/QUERY`, the repo path contains QUERY. The match is not case-sensitive. The most recently used repo wins.
- ssh hosts are not used in a tmux that you reach over ssh. A Ghostty window would open on the remote machine.

`--complete` is the palette's `complete` command. It prints completion candidates, one for each line, as `icon<TAB>name`. The order is the order that `--new` uses. Duplicate names are removed.

| Icon | Candidate |
| --- | --- |
|  | A running tmux session |
|  | A ghq repo name, the most recently used first |
|  | A zoxide directory name |
| 󰑱 | An ssh `Host` alias (local tmux only) |

When you type, the palette shows the icon of the first candidate that starts with your text, and the rest of the name as dim text. Push <kbd>Tab</kbd> (or <kbd>Right</kbd> at the end of the text) to accept it. When your text is the name of a candidate, the result item below the search box shows the icon of that candidate.

**Needs:** tmux, `jq`, `ghq`, `zoxide`, `mtime-sort`, [`ghostty-ssh`](#ghostty-ssh).

## topgrade-run

```sh
topgrade-run           # confirm, then topgrade in this terminal
topgrade-run --force   # also within the cooldown
```

- It appends `~/.local/share/mise/shims` to `PATH`: topgrade and gum are mise tools.
- Cooldown: after a run with every step OK, it writes the time to `${XDG_STATE_HOME:-~/.local/state}/topgrade/last-ok`. A start in the next 6 hours (`TOPGRADE_COOLDOWN_HOURS`) prints `topgrade: skipped, every step passed N min ago`. `--force` or `TOPGRADE_FORCE=1` runs it.
- `gum confirm` asks "Upgrade packages with topgrade now?" on `/dev/tty` (default Yes). No prints `topgrade: skipped` and exits 0; Ctrl-C exits 130. Without gum it starts nothing and exits 1.
- topgrade then runs in the foreground with `/dev/tty` as stdin, so its sudo prompt works under chezmoi too. It ends with `topgrade: every step OK` or `topgrade: failed steps (exit N); see the summary above`, and the exit status is topgrade's.
- Without a terminal (cron, ssh without a tty), it prints a warning and exits 0: sudo would have nowhere to ask.
- Without topgrade, it prints a warning and exits 0.

**Used by:** [90-topgrade](chezmoi-scripts.md#90-topgrade), [`update`](#update). **Needs:** `topgrade`, `gum`.

## update

```sh
update           # every layer, then topgrade, then reload
update --force   # also topgrade within its cooldown
update --apply   # apply every layer; no pull, no upgrade; then reload
update --list    # "<command><TAB><source dir>" per layer
```

1. Every chezmoi layer, in order: `chezmoi`, then each `~/.local/bin/chezmoi-*` wrapper. Wrappers run in name order. Each runs `update --init --refresh-externals` (without `--init` if the source has no `.chezmoi.*.tmpl`). `UPDATE_DEFER_TOPGRADE=1` stops [90-topgrade](chezmoi-scripts.md#90-topgrade).
2. topgrade through [`topgrade-run`](#topgrade-run), in the same terminal. `--force` exports `TOPGRADE_FORCE=1`. A run with failed steps makes the exit status 1.
3. `tmux source-file ~/.config/tmux/tmux.conf` if a tmux server runs, and `pkill -USR2 -x ghostty`.

`--apply` runs `init --apply` (or `apply`) per layer. A failed layer is reported, the others continue, and the exit status is 1. **Used by:** [`dotsync`](#dotsync). **Needs:** `chezmoi`, `topgrade-run`.

## workmux-palette

```sh
workmux-palette
workmux-palette --add BRANCH
workmux-palette --new
workmux-palette --popup DIR CMD…
workmux-palette --do DIR CMD…
```

With no arguments, it prints the **Workmux** palette items:

| Group | Items | Action |
| --- | --- | --- |
| Agents | `workmux status --all --json`: waiting (yellow), done (green), working (blue), idle | `switch-client` to the agent pane |
| Worktrees: `<repo>` | `workmux list --json` (not the main checkout); open ones green | `workmux open` |
| New | **New worktree** | `--new`: `gum input` for a branch, then `workmux add -l shell BRANCH` |
| Workmux | **Dashboard**, **Sidebar**, **Last done** | |
| Close | One per open worktree | `workmux close` (keeps worktree and branch) |
| Merge | One per worktree | `workmux merge` in a popup |
| Remove | One per worktree | `workmux remove` in a popup |

- `--add BRANCH`: the `query` item; `workmux add -l shell BRANCH` in the pane directory.
- `--popup DIR CMD…`: CMD in a full-width popup that closes on success and shows `[exit N]` on failure.
- `--do DIR CMD…`: CMD in place; a failure shows the last output line as a tmux message.

**Needs:** tmux, `jq`, `git`, `gum`, `workmux`.

## yazi-nvim-open

`yazi-nvim-open [vsplit|split|tabedit] <file>…` is the yazi `edit` opener. In a Neovim terminal (`$NVIM` set), it sends each absolute path to the host nvim: `nvim --server "$NVIM" --remote-expr 'v:lua.EditFromYazi(mode, path)'` (`yazi_session.lua` in the nvim config). Outside Neovim it `exec`s `nvim`; the split modes do nothing. `YAZI_OPEN_TRACE=<file>` logs each call. **Needs:** `nvim`, `realpath`.
