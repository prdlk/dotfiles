# Scripts

The shell-agnostic executables in ~/.local/bin — usage, behavior, and dependencies for each.

`dot_local/bin/` holds standalone `sh`, `bash`, and `python3` executables. The `executable_` prefix is a chezmoi attribute that sets the executable bit and is dropped from the target name, so `dot_local/bin/executable_pj` becomes `~/.local/bin/pj`. bash, zsh, and fish all put `~/.local/bin` on `PATH`, so every shell runs the same implementation.

This page covers the general-purpose scripts. The Omarchy desktop scripts (`cp-appid`, `free-router`, `kitty-day-save`, `omarchy-*`) are part of the desktop layer and are documented in [its Scripts page](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/scripts.md); `~/.local/bin/chezmoi-desktop` runs chezmoi against that layer ([Installation](../installation.md#omarchy-desktop-layer)).

## Why some helpers are shell functions

A script runs as a child process, and a child cannot change its parent shell's working directory or read the parent's in-memory history. Helpers that need to do either are therefore defined as shell functions, ported three times: `fish/functions/*.fish`, `bash/functions/*.bash`, and `zsh/functions/*.zsh`.

| Helper | Why it must be a function |
| --- | --- |
| `yy` (and fish's `y`) | cds into the directory yazi exited in |
| `c` | cds when given an argument |
| `cd` | Replaces the `cd` builtin with a zoxide fallback |
| `ghg`, `ghn`, `gho` | cd into a repo that was picked or cloned |
| `clip-last` | Reads the shell's own history (`$history[1]` in fish, `fc` in bash/zsh) |

For `ghg` and `ghn`, the work lives in a script that prints a directory on stdout (and everything else on stderr). The shell function captures that path and cds into it. `ghg`'s script is named `ghg-clone` because an unrelated cargo binary already uses the name `ghg`. `gho` has no script: the function reads the path from `tv ghq-repos` ([television](../tools/television.md#ghq-repos)).

Only the helpers in the table above are shell functions; every other helper, including the former fish functions (`czs`, `gtm`, `yays`, `hermes`, `omp-continue`, …), is a script here, so fish, bash and zsh run the same one. See [fish functions](fish.md#functions).

## Overview

| Script | Language | One line |
| --- | --- | --- |
| [`ai`](#ai) | sh | Pick an AI CLI with gum and launch it |
| [`atuin-pick`](#atuin-pick) | python3 | atuin history picker for a kitty or tmux split |
| [`brave-new-tab`](#brave-new-tab) | sh | Open a URL in a new Brave Origin tab |
| [`c2p`](#c2p) | sh | code2prompt with an fzf-picked template |
| [`czs`](#czs) | sh | chezmoi sync: re-add drifted files, commit and push the source repo |
| [`dotsync`](#dotsync) | sh | Commit, rebase and push every config repo, then `chezmoi apply` |
| [`extract_agents`](#extract_agents) | sh | Copy all `AGENTS.md` files into a directory tree |
| [`fab`](#fab) | sh | fzf picker for Fabric patterns |
| [`gdc`](#gdc) | sh | Discard all git changes after confirmation |
| [`gh-sonr-org-migrate`](#gh-sonr-org-migrate) | bash | Consolidate `*sonr*` GitHub orgs into `sonr-io` |
| [`gh-wiki`](#gh-wiki) | bash | Clone a GitHub wiki and build one PDF from its pages |
| [`ghg-clone`](#ghg-clone) | sh | `ghq get` and print the clone path |
| [`ghn`](#ghn) | sh | Create a private repo, clone it, print the path |
| [`ghostty-ssh`](#ghostty-ssh) | sh | Ghostty window on another host's tmux session, tinted with its accent |
| [`ghqsync`](#ghqsync) | sh | Commit, rebase and push every ghq clone we can push to |
| [`git-summary`](#git-summary) | sh | Aggregate a repo's `AGENTS.md` files with code2prompt |
| [`goliath`](#goliath) | sh | Shell or command on goliath over plain ssh to its tailnet address |
| [`gop`](#gop) | sh | Open the current repo's web page |
| [`gtm`](#gtm) | bash | Migrate GitHub repos to a prad.codes (Gitea) org |
| [`hermes`](#hermes) | sh | Run hermes on goliath; the desktop app runs locally against it |
| [`host-accent`](#host-accent) | sh | A remote host's accent colors; `--tmux` sets tmux's tab accent over ssh |
| [`launch_omp_livediff_overlay`](#launch_omp_livediff_overlay) | sh | omp overlay plus a livediff split in kitty |
| [`lc-elir`](#lc-elir) | sh | Run `/leetcode-eli5` via omp on picked solutions |
| [`mandible-pick`](#mandible-pick) | bash | fzf-pick a command, then open it in mandible |
| [`mdcp`](#mdcp) | sh | Fetch a URL as Markdown, copy it, preview it |
| [`mdp`](#mdp) | sh | fzf Markdown picker with mdfried preview |
| [`mtime-sort`](#mtime-sort) | sh + perl | Sort path lines newest-first by mtime |
| [`omp-continue`](#omp-continue) | sh | nvim + `omp --continue` + treemux tmux layout for this directory |
| [`omp-session`](#omp-session) | python3 | Resume or start omp for the current repo; backend of the `omp-sessions` cable |
| [`pj`](#pj) | bash | Task runner across every project task source, on a tv cable |
| [`pj-palette`](#pj-palette) | bash | pj's tasks plus quick actions as a tmux-palette source |
| [`ssh-tmux`](#ssh-tmux) | sh | ssh to a host and attach to (or create) its tmux session |
| [`tmux-sessions`](#tmux-sessions) | bash | Session/window/ssh-host/zoxide switcher as a tmux-palette source |
| [`workmux-palette`](#workmux-palette) | bash | workmux agents and worktrees as a tmux-palette source |
| [`yays`](#yays) | sh | `yay -S` with only the sudo prompt |
| [`yazi-nvim-open`](#yazi-nvim-open) | sh | yazi opener that targets the host Neovim |

## ai

```sh
ai
```

Shows `gum choose --header 'AI CLI'` with `claude`, `opencode`, `codex`, `hermes`, and `fractal`, then `exec`s the choice. `claude` runs as `claude --dangerously-skip-permissions`; the others run as the bare binary name. Esc or Ctrl-C exits 0.

**Needs:** `gum` and the chosen CLI.

## atuin-pick

```sh
atuin-pick
```

Opens atuin's interactive search (`atuin search -i --filter-mode directory`), limited to history from the current directory. It then `exec`s an interactive `fish`. If you picked a command, the new fish runs `echo '❯ <cmd>'; <cmd>` via `-C` (`--init-command`), so aliases resolve, a `cd` persists, and the prompt appears below the output. Esc starts a plain fish.

It is written for launch contexts where atuin's shell init never ran. It runs `atuin` from `PATH` and seeds `ATUIN_SESSION` from `atuin uuid` if unset.

**Launched by:** <kbd>ctrl+shift+p</kbd> in kitty. `kitty.conf` opens it in a horizontal split (`launch_hs atuin-pick`). Under the kitty-tmux profile, `tmux.conf` runs it with `tmux split-window -v -l 25%` in the current pane's directory. See [kitty](../terminal/kitty.md) and [atuin](atuin.md).

**Needs:** `python3`, `atuin`, `fish`.

## brave-new-tab

```sh
brave-new-tab <url>
```

Runs `brave-origin --new-tab <url>` detached with `setsid -f`. With Brave Origin running, the URL opens as a tab in its last active window; otherwise Brave Origin starts with it. Exits 2 unless given exactly one argument.

A URL without a scheme gets one from its host (port and path ignored): `localhost`, `*.localhost`, `*.local`, and `127.*` get `http://`, everything else `https://`. URLs containing `://`, and `about:` URLs, pass through unchanged.

| Argument | Opens |
| --- | --- |
| `example.com/path` | `https://example.com/path` |
| `localhost:3000` | `http://localhost:3000` |
| `printer.local` | `http://printer.local` |
| `http://example.com` | `http://example.com` |

**Needs:** `brave-origin` (`brave-origin-bin`), `setsid` (util-linux).

## c2p

```sh
c2p
```

Lists `*.hbs` files under `~/.config/code2prompt` with `fd`, lets you pick one with fzf, and `exec`s `code2prompt --template <file>`.

**Needs:** `fd`, `fzf`, `code2prompt`.

## czs

```sh
czs                 # every managed file
czs ~/.config/fish  # scope status and re-add to targets
```

Prints `chezmoi status` and runs `chezmoi re-add` for drifted files (templates are never overwritten), commits the source repo (`chezmoi source-path`) if dirty, then `git pull --rebase --autostash` and `git push` when ahead of upstream, including leftovers from a failed push. Messages print with a `chs:` prefix.

**Needs:** `chezmoi`, `git`.

## dotsync

```sh
dotsync          # sync every repo, then chezmoi apply
dotsync --list   # print the repos it would sync
```

Brings every config repo on the machine in line with its remote in one pass.

**Repos.** The dotfiles source (`chezmoi source-path`), the [desktop layer](https://prad.codes/env/omarchy-desktop) source when `chezmoi-desktop` and `~/.local/share/omarchy-desktop` exist, and the `git-repo` externals of both whose origin sits next to one of those sources: same GitHub owner as [prdlk/dotfiles](https://github.com/prdlk/dotfiles) or same Gitea org as env/omarchy-desktop. On an Omarchy machine that is kitty, nvim, television, yazi, `~/.omp` and `~/.config/omarchy`; third-party externals (tpm, the bat syntax, agent-root, freellmapi) are left to chezmoi's own pull. Submodules (the desktop layer's `dot_config/hypr`) are synced deepest first, before their parent, so the parent commits the new pointer.

**Per repo**, in order:

1. Detached HEAD: skipped.
2. Uncommitted changes: `gh commit --auto` ([gh-commit](https://github.com/prdlk/gh-commit)) groups them by scope and commits them with generated messages. Anything still uncommitted afterwards skips the repo.
3. No upstream: skipped.
4. `git pull --rebase`. On a conflict the rebase is aborted and the repo is left with its local commits.
5. `git push` when ahead.

Then `chezmoi apply`, which on Omarchy also applies the desktop layer. Every skipped or failed repo is reported on stderr and makes the exit status 1; the other repos still sync.

It is not named `sync`: `~/.local/bin` precedes `/usr/bin` on `PATH`, and coreutils `sync` flushes disks for scripts such as `omarchy-provision-hardware`.

**Needs:** `git`, `chezmoi`, `gh` with the `prdlk/gh-commit` extension (and its `opencode`).

## extract_agents

```sh
extract_agents <output-dir>
```

Creates `<output-dir>` and copies every `AGENTS.md` below the current directory into it with `cp --parents`, keeping the relative paths.

**Needs:** `fd`, GNU `cp` (`--parents`).

## fab

```sh
fab
some-command | fab
```

Reads `~/.config/fabric/pattern_explainations.json`. fzf lists pattern names, the preview pane (right, 60%, wrapped) shows each description, and <kbd>ctrl-/</kbd> toggles the preview. The picked pattern runs as `fabric-ai --pattern <name>`, falling back to `fabric` if `fabric-ai` is not installed. Piped stdin is buffered to a temp file and fed to the pattern; the temp file is removed on exit.

**Needs:** `jq`, `fzf`, `fabric-ai` or `fabric`, and the pattern JSON.

## gdc

```sh
gdc
```

Asks `gum confirm "Discard all uncommitted changes? This is irreversible."`. On yes, runs `git reset --hard HEAD` and `git clean -fd`.

**Needs:** `gum`, `git`.

## gh-sonr-org-migrate

```sh
gh-sonr-org-migrate
```

Its flow:

1. **Preflight**

   Checks that `gh`, `gum`, and `jq` exist and that `gh auth status` succeeds.

2. **Discover**

   Lists your GitHub orgs whose login contains `sonr`, excluding the target `sonr-io`. You pick which to migrate with `gum choose --no-limit`.

3. **Transfer**

   For each repo in each org, runs `gh api -X POST repos/<org>/<repo>/transfer -f new_owner=sonr-io`. If the name already exists in `sonr-io`, `gum input` asks for a new name (default `<org>-<repo>`). An empty name skips the repo.

4. **Settle**

   Waits 30 seconds (`gum spin`), because GitHub transfers are asynchronous.

5. **Delete**

   For every selected org that had no failed transfers and now has zero repos, asks `gum confirm` and then `gh api -X DELETE orgs/<org>`.

**Needs:** `gh` authenticated as owner of every org involved, `gum`, `jq`.

## gh-wiki

```sh
gh-wiki <wiki url> [-o OUTPUT.pdf] [-t TEMPLATE] [-d] [-k]
```

Shallow-clones the wiki (a plain repo URL becomes its `.wiki.git` URL) into `/tmp`, then joins `Home.md` first and the other pages alphabetically (`_*` pages skipped) into one document, one chapter per page, and renders it with pandoc: table of contents, numbered sections, title page, `-t` template (default `eisvogel` from `~/.local/share/pandoc/templates`; the pandoc default when missing). The PDF defaults to `<repo>-wiki.pdf` in the current directory. `-d` renders with the `pandoc/extra` Docker image instead of the local pandoc; `-k` keeps the clone. No URL prints usage.

**Needs:** `git`, `gum`, and either `pandoc` with `xelatex` or `tectonic`, or `docker` (`-d`).

## ghg-clone

```sh
ghg-clone <repo>
```

Runs `ghq get <repo>`, with its output sent to stderr. It then works out the on-disk path: it strips the scheme, any `user@`, the scp-style colon, and a trailing `.git`, and prefixes `github.com/` when the input has no host. It checks that `$(ghq root)/<host>/<user>/<repo>` exists, runs `zoxide add` on it if zoxide is installed, and prints the path.

Accepts `https://…`, `ssh://…`, `git@host:user/repo`, `host/user/repo`, or `user/repo`.

**Mirrors.** After the clone, it sets up a [prad.codes](../tools/git.md) mirror when the repo has none. All of it talks on stderr and never fails the clone:

| Cloned from | Mirror | Skipped when |
| --- | --- | --- |
| `github.com/<owner>/<name>` | Pull mirror into a prad.codes org, every 8h (`gt repo migrate --mirror --mirror-interval 8h`, authenticated with `gh auth token` on stdin, private if the GitHub repo is). `gum choose` picks the org, preselected from GitHub's primary language: Go → `go`, Python → `py`, Rust → `rs`, Dart → `dart`, TeX → `tex`, JS/TS/Astro/Svelte/Vue/HTML/CSS → `js`, Markdown/MDX → `md`, anything else → `env`. Esc skips | You are not an admin of the GitHub repo, or a prad.codes repo already pulls from it (`original_url`) |
| `prad.codes/<org>/<name>` | Push mirror to `github.com/<you>/<name>` on every push and every 8h, with a first sync right away. After a `gum confirm`, it creates the GitHub repo (same visibility) if missing; an existing one is overwritten by the mirror pushes, which the prompt says | The repo is itself a pull mirror, or already has a push mirror |

Both mirrors store your `gh` OAuth token in prad.codes as the remote credential. Without a terminal (no `gum` prompt), nothing is mirrored.

**Used by:** the `ghg` shell function, which cds into the path, clears the screen, and runs `onefetch`. [`gtm`](#gtm) also uses it to clone migrated repos.

**Needs:** `ghq` (`GHQ_ROOT=~/Code`, exported by fish, zsh, and bash), optional `zoxide`. Mirrors need `gh`, `gt` (gitea-cli, logged in to prad.codes: `gt auth login --host https://prad.codes`), `jq`, and `gum`; without any of them the step is skipped, and without the login it says so and leaves the clone as it is. Every `gt` call names `--host https://prad.codes`.

## ghn

```sh
ghn <org>/<repo-name>   # host is wherever <org> lives
ghn <repo-name>         # pick host and org with gum
ghn --orgs              # list "<org><TAB><host>" for both hosts
```

Creates a new **private** repo and clones it:

- **prad.codes** (Gitea): an org from `gt org list`, then `gt repo create <org>/<name> --private` and `ghq get https://prad.codes/<org>/<name>`.
- **github.com**: your GitHub user or one of its orgs (`gh api user/orgs`), then `gh repo create <owner>/<name> --private` and `ghq get`.

With `<org>/<repo-name>`, the host is the one that has `<org>`; if both have it, `gum choose` asks, and an org on neither is an error. With a bare name, you pick the host and then the org with `gum choose`. The script prints the clone directory, and the `ghn` shell function cds into it. In fish, <kbd>Tab</kbd> after `ghn ` completes `<org>/` from `ghn --orgs` (fetched once per shell, see [fish completions](fish.md#completions)).

**Needs:** `gum`, `ghq`, `gt`, and `gh`.

## ghostty-ssh

```sh
ghostty-ssh HOST [SESSION]   # SESSION defaults to main
```

Writes `~/.cache/ghostty-ssh/<host>.conf` (`command` [`ssh-tmux`](#ssh-tmux) `HOST SESSION`, `title` HOST, `background` the host's glass from [`host-accent`](#host-accent), `class` `com.mitchellh.ghostty.ssh_<host>`) and runs `ghostty --config-file=` it; on macOS `open -na Ghostty --args --config-file=…`. The per-host app id gives each host its own Ghostty instance, so running it again opens another window. `SUPER + SHIFT + G` is `ghostty-ssh goliath`. See [Ghostty](../terminal/ghostty.md#ssh-windows).

**Needs:** `ghostty`, `ssh`, `ssh-tmux` and `host-accent` next to it.

## ghqsync

```sh
ghqsync          # sync every repo
ghqsync --list   # print the repos it would sync
```

[`dotsync`](#dotsync) for the ghq clones: the same per-repo sequence (detached HEAD skipped, `gh commit --auto` for uncommitted changes, no upstream skipped, `git pull --rebase` with the rebase aborted on a conflict, `git push` when ahead), without the `chezmoi apply` at the end.

**Repos.** Every `ghq list -p` clone whose `origin` is `github.com/prdlk/*`, `github.com/wltbs/*`, `github.com/sonr-io/*` or anything on `prad.codes`, matched on the URL (https, ssh or scp-like) rather than the clone path. Third-party clones (tpm, agent-root, …) are never touched. Submodules whose origin matches too are synced deepest first, before their parent. Every skipped or failed repo is reported on stderr and makes the exit status 1; the other repos still sync.

**Needs:** `git`, `ghq`, `gh` with the `prdlk/gh-commit` extension (and its `opencode`).

## git-summary

```sh
git-summary [code2prompt flags…]
```

From anywhere inside a git repo, runs `code2prompt <repo-root> --include AGENTS.md --include "**/AGENTS.md" --template ~/.config/code2prompt/agents-md.hbs`. Extra flags such as `--output-file` or `--tokens` are passed through.

**Needs:** `git`, `code2prompt`, and the `agents-md.hbs` template.

## goliath

```sh
goliath               # login shell on goliath
goliath <command…>    # run a remote command, with a terminal (ssh -t)
```

Plain `ssh goliath` (host settings in `~/.ssh/config`: `HostName` is goliath's Tailscale address, the same at home and away). A remote command gets no login shell, so no locale; `goliath` runs it as `env LANG=$LANG <command…>` (`C.UTF-8` when `LANG` is unset), else a remote tmux client is not UTF-8 and draws powerline glyphs as `_`.

The goliath [Ghostty ssh window](../terminal/ghostty.md#ssh-windows) (`SUPER + SHIFT + G`) is [`ghostty-ssh goliath`](#ghostty-ssh) ([SSH](../tools/ssh.md)).

**Needs:** `ssh`.

## gop

```sh
gop                 # origin, else upstream, else first remote
gop upstream        # a named remote
gop owner/repo      # github.com/owner/repo
gop <url>           # any https/ssh/scp remote URL
```

Opens a repo's web page for any forge whose URL layout is `https://<host>/<owner>/<repo>`, such as github.com and prad.codes. It reduces any remote form to `<host>/<owner>/<repo>`: it drops credentials, drops the port on `ssh://` and `git://` remotes, keeps the port and plain `http` on `http://` remotes, and strips `.git`. It then runs `$BROWSER` (default `xdg-open`) on the result.

**Needs:** `git`, a browser or `xdg-open`.

## gtm

```sh
gtm                       # fzf multi-select from gh repo list
gtm <owner>/<repo>        # or any github.com URL
cd "$(gtm <owner>/<repo>)"
```

Migrates GitHub repos to a prad.codes (Gitea) org with `gt repo migrate`. You pick the target org and the migration options (wiki, issues, labels, pull-requests, releases, milestones, lfs, mirror) with gum; issues, labels, pull requests, releases or milestones switch the import to `--service github` and cannot be combined with mirror. The GitHub token (`gh auth token`) reaches gt on stdin, and private repos stay private. Afterwards it offers to clone the results with [`ghg-clone`](#ghg-clone). A script cannot cd its caller: when exactly one repo is cloned, its path is printed on stdout; progress goes to stderr. `-h`/`--help` prints usage.

**Needs:** `gh` (logged in), `gt` (gitea-cli), `gum`, `jq`, `fzf` (no-argument mode).

## hermes

```sh
hermes [args…]        # runs on goliath: ssh -t goliath hermes args…
hermes desktop|gui    # local desktop app against goliath
```

Proxies every subcommand to goliath over `ssh -t`, with goliath's `~/.local/bin` on `PATH` and each argument quoted for the remote shell. `hermes desktop` and `hermes gui` run the next `hermes` on `PATH` after this script with `HERMES_DESKTOP_REMOTE_URL` set to goliath's Tailscale URL. `.chezmoiignore.tmpl` keeps `~/.local/bin/hermes` off goliath, which has its real hermes there.

**Needs:** `ssh` (host `goliath`); a local `hermes` for the desktop app.

## host-accent

```sh
host-accent HOST     # prints "ACCENT PLATE GLASS", e.g. #ffbd5e #453928 #372f24 for goliath
host-accent --tmux   # in tmux.conf: set @tab-active-fg/@tab-active-bg when started over ssh
```

The accent of a remote host, matched by short name (up to the first dot). The known hosts are pinned so no two look alike, each under its ssh alias and its own hostname (what its tmux reports): goliath orange, prad-codes (srv748236) cyan, rsshub (srv933705) green, srv669808 yellow, srv751718 purple, srv910053 red. Any other host gets one of cyberdream's non-blue accents (orange, red, green, yellow, purple, cyan, magenta) by `cksum` of the short name, the same color from every machine. Blue stays local. PLATE is the accent mixed 20% into `#16181a` (tmux's active tab), GLASS 14% (the [Ghostty ssh window](../terminal/ghostty.md#ssh-windows) background). `--tmux` does nothing unless `$SSH_CONNECTION` is set, and uses `$TMUX_HOST_ACCENT` ("ACCENT PLATE", passed by the connecting machine's [`ssh-tmux`](#ssh-tmux)) when that is set.

**Needs:** `cksum`; `tmux` for `--tmux`.

## launch_omp_livediff_overlay

```sh
launch_omp_livediff_overlay
```

Inside kitty with remote control enabled, runs `kitty @ launch --type=overlay-main --cwd=current omp`, then opens `livediff` in a `vsplit` next to that window with `--keep-focus`. It relies on `$KITTY_LISTEN_ON` rather than a hard-coded socket, because kitty appends `-PID` to `listen_on` socket names. It exits with an error if the variable is unset.

**Needs:** kitty with `allow_remote_control`/`listen_on` ([kitty](../terminal/kitty.md)), `omp` ([AI agents](../ai/README.md)), `livediff`.

## lc-elir

```sh
lc-elir [root]
```

Finds numbered LeetCode solution files (`^\d+\..+\.(js|ts)$`, for example `1365.some-slug.js`) under `root` (default `.`). fzf multi-selects them, showing the last three path segments with a `bat` preview of the first 40 lines. Each pick runs `omp -p "/leetcode-eli5 <file>"`.

**Needs:** `fd`, `fzf`, `bat`, `omp`, and the `/leetcode-eli5` omp command.

## mandible-pick

```sh
mandible-pick
```

`mandible` (installed with cargo, `~/.cargo/bin`) needs a tool to open, so this asks for one first. fzf lists the executables installed in the `PATH` directories, without shell builtins, keywords, or aliases. <kbd>enter</kbd> opens the highlighted command. If the query contains a space (`git remote add`) or matches nothing, <kbd>enter</kbd> uses it exactly as typed, so mandible opens at that subcommand path. Then it `exec`s `mandible <tool> [subcommand…]`. <kbd>esc</kbd> exits quietly. The command list is built with a bash loop rather than GNU `find -printf`.

**Used by:** the tmux-palette **mandible** item (alias `man`), which runs it in a popup. See [tmux](../terminal/tmux.md#command-palette).

**Needs:** `mandible`, `fzf` 0.51+ (`--with-shell`, `transform`, `accept-or-print-query`).

## mdcp

```sh
mdcp <url>
```

Fetches the URL as Markdown with `curl.md`, copies it with `wl-copy`, then pastes it back with `wl-paste` into `mdfried` for a rendered preview.

**Needs:** `curl.md`, `mdfried`, and `wl-clipboard` (`wl-copy`/`wl-paste`, Wayland). It does not work on macOS.

## mdp

```sh
mdp
```

Lists `*.md` files up to 3 directories deep with `fd`. fzf shows an `mdfried` preview (right, 60%, wrapped), and the pick opens in `mdfried`.

**Needs:** `fd`, `fzf`, `mdfried`.

## mtime-sort

```sh
… | mtime-sort [--repo]
```

Reads lines on stdin and prints them newest-first by the mtime of each line's last tab-separated field (the whole line when it has no tab). With `--repo`, it stats `<path>/.git/index` first, so a repo sorts by its last git activity. Lines whose path does not exist are dropped. Ties keep input order.

**Used by:** every custom [television](../tools/television.md) cable except `agents` and `omp-sessions`, and `pj --list`. tv layers match quality and frecency on top of this order.

**Needs:** `perl`.

## omp-continue

```sh
omp-continue
```

Runs `nvim +OmpContinue!`: nvim restores this worktree/branch session, omp resumes this directory's latest session (`omp --continue`) in a pane below nvim (33% of its height) and takes the focus, and the treemux file tree opens at the window's right edge; as the last step the omp pane is zoomed (`prefix z` unzooms it). The layout is nvim's `:OmpContinue` (`~/.config/nvim/lua/config/omp_term.lua`; the bang adds the zoom, so workmux's `nvim +OmpContinue` stays unzoomed) and needs tmux; outside tmux it starts a new tmux session for it.

**Launched by:** <kbd>ctrl-a</kbd> in fish.

**Needs:** tmux, `nvim` with the nvim external, `omp`.

## omp-session

```sh
omp-session
```

Starts or resumes omp for the current git repo by fixed rules, so <kbd>ctrl-a</kbd> never asks when the answer is obvious.

| HEAD | Does |
| --- | --- |
| Default branch | Resumes the newest session on it when that session was written less than 3 hours ago. Otherwise opens the `omp-sessions` [television](../tools/television.md#omp-sessions) cable over all of the repo's sessions; <kbd>enter</kbd> resumes the pick, <kbd>esc</kbd> returns to the prompt. With no sessions at all it starts a new one |
| Any other branch | Resumes the newest session on that branch, or starts a new one |
| Detached | Opens the `omp-sessions` cable (a new session when there are none) |
| Outside a git repo | Plain `omp` |

Resuming runs `omp --resume <session file>`; omp switches to the session's own cwd. `omp-session --new` runs plain `omp`; it is the cable's <kbd>ctrl-n</kbd> action. Every path ends in `exec omp`, so omp replaces the script and the tmux window is named `omp`, not `python3`.

**Sessions.** Every `*/*.jsonl` under `$PI_CODING_AGENT_DIR/sessions` (default `~/.omp/agent/sessions`) whose `session` header `cwd` is the worktree root or below it, excluding worktrees nested inside it. Session age is the file's mtime (the last write).

**Branches.** omp does not record the git branch. A session's branch is the one HEAD was on when the file was last written, replayed from the worktree's `git reflog` (`checkout: moving from A to B`, `Branch: renamed`, `rebase (finish): returning to`). Sessions older than the oldest reflog move belong to the branch that move left; with no moves they all belong to the current branch. The default branch is `origin/HEAD`, else `init.defaultBranch`, `main`, or `master`, whichever exists.

**Entry points.** The cable calls back into the script:

| Command | Does |
| --- | --- |
| `omp-session --list` | Prints `<age> <branch> <title>[ · <subdir>]<TAB><session file>` per session, newest first. The title is omp's session title, else the first user message |
| `omp-session --preview FILE` | Title, last-write time, cwd, then the text of every user and assistant message (thinking, tool calls, and tool results skipped) |
| `omp-session --resume FILE` | `exec omp --resume FILE` (enter); under the launcher, hands the arguments back instead (see below) |
| `omp-session --new` | `exec omp` (ctrl-n); under the launcher, likewise |

**Picker.** The launcher runs `tv omp-sessions --inline` with `OMP_SESSION_STATE` set to a temp file. `--resume` and `--new` write omp's arguments to it as JSON and exit, and the launcher then execs omp itself; if tv ran omp, the python launcher would stay the pane's foreground process group leader and tmux would name the window after it. An empty file means the picker was cancelled: the launcher prints `\033[A` to `/dev/tty` so the shell redraws the prompt in place; the key bindings just repaint.

**Launched by:** <kbd>ctrl-a</kbd> in zsh (fish's <kbd>ctrl-a</kbd> runs [`omp-continue`](#omp-continue)). <kbd>ctrl-n</kbd> at the prompt runs `omp` directly, not this script.

**Needs:** `python3`, `git`, `omp`, `tv`.

## pj

```sh
pj [extra args…]
```

A task runner that searches every task source in the project and lets you pick one in the `pj` [television](../tools/television.md#pj) cable.

**Sources.** Each is listed only when its runner is installed:

| Source | Found in | Runner |
| --- | --- | --- |
| npm scripts | `package.json` | package manager from `packageManager`, else from the lockfile (`bun.lock[b]`, `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`, searched upward), else `npm`, then `<pm> run` |
| Make | `GNUmakefile`, `makefile`, `Makefile` | `make`. Targets come from a text parse of rules and `.PHONY`; `make -p` is avoided because it would run `$(shell …)` |
| just | `justfile`, `.justfile`, `Justfile`, `JUSTFILE` | `just` |
| mise | `mise.toml`, `.mise.toml`, `mise/config.toml`, `.mise/config.toml`, `.config/mise/config.toml`, or a `mise-tasks`/`.mise/tasks`/`mise/tasks` dir | `mise run`. Hidden tasks are skipped, and tasks inherited from parent directories are filtered out |
| devbox | `devbox.json` `shell.scripts` | `devbox run` |
| poe | `pyproject.toml` `[tool.poe.tasks]` | `poe`, else `uv run poe` |
| pdm | `[tool.pdm.scripts]` (skips `_*` and `post_*`) | `pdm run` |
| rye | `[tool.rye.scripts]` | `rye run` |
| taskipy | `[tool.taskipy.tasks]` | `task`, else `uv run task` |
| hatch | `[tool.hatch.envs.<env>.scripts]` as `env:name` | `hatch run` |
| console scripts | `[tool.poetry.scripts]`, `[project.scripts]` | `poetry run` for Poetry projects, else `uv run` |

**Scanning.** Walks from `$PWD` up to the git toplevel, inclusive. Outside a repo it stops at the first directory that produced tasks.

**Picker.** `pj` writes the records to a temp file and runs `tv pj --inline --source-command "cat <tmp>" --input-header <project root>`. Rows are tagged with the tool (`npm`, `pnpm`, `bun`, `make`, `just`, `mise`, `poe`, `py`, …), so typing a tool name filters to it. A directory column appears when more than one project contributed tasks. Tasks are sorted by their manifest's mtime, newest first, through `mtime-sort`. The preview shows the task body: the npm script string, the Make recipe, `just --show`, `mise tasks info`, the devbox script, or the pyproject entry.

**Entry points.** The cable calls back into the script:

| Command | Does |
| --- | --- |
| `pj --list` | Prints tab-separated records: display, kind, target, root, runner, manifest |
| `pj --preview KIND TARGET ROOT FILE` | Prints the task body for the preview pane |
| `pj --run KIND TARGET ROOT RUNNER` | Runs the task (enter) |

**Run.** cds into the task's directory and `exec`s the runner. Extra arguments given to `pj` travel to the task through `$PJ_EXTRA` (shell-quoted), with `--` inserted for `npm run`, `mise`, and `devbox`. Tasks named `dev`, `start`, `serve`, `watch`, or namespaced variants like `dev:web` are wrapped in `openlogs` (found on `PATH`, via `mise which`, or in mise's node installs) for a live log tail. Without openlogs they run unwrapped, with a note.

**Env.** `PJ_QUIET=1` suppresses the "no task sources found" error (exit status stays 1). The <kbd>down</kbd> bindings use it. `PJ_STATE=FILE` makes `pj` write `open` to `FILE` before launching the picker, and `pj --run` writes `ran`; the file stays empty when there are no task sources. The key bindings read it to tell no tasks, a cancelled picker, and a task that printed output apart and redraw the prompt to match. `pj` itself does no cursor handling, so typing `pj` behaves like any command.

**Launched by:** <kbd>ctrl-p</kbd>, and <kbd>down</kbd> on an empty prompt, in fish, zsh, and bash.

**Needs:** `bash`, `tv`, `mtime-sort`, `jq`, `python3` 3.11+ (for `tomllib`), plus whichever runners the project uses.

## pj-palette

```sh
pj-palette
pj-palette --run KIND TARGET ROOT RUNNER
pj-palette --cmd ROOT CMD…
pj-palette --win SESSION NAME ROOT CMD…
pj-palette --bg NAME [ROOT CMD…]
pj-palette --omp
```

The source of the **Project Tasks** [tmux command palette](../terminal/tmux.md#command-palette) (`palettes/tasks.json`). Open it with tmux `prefix t`, Ghostty <kbd>ctrl+shift+p</kbd> or <kbd>ctrl+shift+space</kbd>, or the "Project Tasks" item in the main palette.

With no arguments it reads the active pane's directory (`tmux display -p '#{pane_current_path}'`) and prints palette items as JSON, grouped by category:

| Group | Items | Shown when |
| --- | --- | --- |
| Running | Every background task window still alive (any session), as `<task>` with its session and window index; selecting one switches to it. Then every `<session>:omp` session, which reopens its popup | A long-running item was started and not stopped, or omp is running |
| Quick | `<pm> install` (alias `install`, `i`), `<pm> run dev` (`dev`) | `package.json` at the project root. The package manager comes from `packageManager`, then the lockfile, as in `pj` |
| Quick | `uv sync` (`sync`), `uv run python` (`py`, `repl`) | `pyproject.toml` and `uv` installed |
| Quick | `make` (default target; `m`, `build`) | A Makefile and `make` |
| Quick | `go run .`, `cargo run` | `go.mod` / `Cargo.toml` and the toolchain |
| Quick | `docker compose up` (`up`, `compose`) | `compose.y(a)ml` or `docker-compose.y(a)ml` at the project root and `docker` |
| Tasks: `<tool>` | Every record from `pj --list`: npm/bun/pnpm/yarn scripts, Make, just, mise, devbox, pyproject task tables and console scripts | Whatever `pj` finds walking up to the git root |

The project root is the git toplevel, else the pane's directory.

**Run.** One-off items open a full-width split along the bottom of the window (`split-window -v -f -l 25%`), 25% of its height, in the task's directory. The command is passed to `split-window` as separate arguments, so no shell reparses it. `--run` calls `pj --run`, which keeps pj's `openlogs` wrapping of `dev`/`start`/`serve`/`watch` tasks, and `--cmd` runs a quick action. While the command runs, <kbd>ctrl-c</kbd> stops only the command (the script traps `SIGINT`), so the output stays. Once the command exits, the script prints `[exit N] enter or ctrl-c to close`, and <kbd>enter</kbd> or <kbd>ctrl-c</kbd> closes the pane; other keys are ignored.

**Background.** Long-running items, marked `· background`, are `<pm> run dev`, `docker compose up`, and pj tasks named `dev`/`start`/`serve`/`watch`/`preview` or with one of those as a `:` segment (`dev:web`, `api:dev`). They run through `--win` in a new window of the session the palette was opened from (`new-window -d`, so focus stays where it was), named `bg:<task>:<n>`: the task is the pj task's name, `dev` for `<pm> run dev`, `compose` for `docker compose up`, and `<n>` is the lowest number not taken by another `bg:<task>:` window in the session, so two projects' dev servers in one session are `bg:dev:1` and `bg:dev:2`. `-n` turns automatic-rename off for the window. Window options `@pj_bg_task` (the task) and `@pj_bg_root` (its root) mark it. A task runs once per root and session: picking it again while it runs (also through the quick item and the pj task for the same `dev` script) starts no second copy, and a tmux message names the window that has it. <kbd>ctrl-c</kbd> in the window stops the task and closes the window. If the task exits on its own, the `[exit N]` prompt keeps its output until <kbd>enter</kbd>.

**omp.** tmux `prefix a` runs `pj-palette --bg <session>:omp <pane cwd> omp`: omp runs in a detached session `<session>:omp` (`status off`, `detach-on-destroy on`, `@pj_task` set to the directory), shown in a full-width popup below the tab bar ([`popup-full.sh`](../terminal/tmux.md#popups)). omp needs <kbd>q</kbd>, so the session's `key-table` is `pj-app`: <kbd>ctrl-c</kbd> hides the popup, <kbd>ctrl-q</kbd> kills the session (quits omp), other keys reach omp (prefix bindings still work). `prefix a` inside any session with `@pj_task` also hides, which makes `prefix a` a toggle. The popup border shows only the session name. Session names contain `:`, so the script targets them by id (`$N`). (Ghostty <kbd>ctrl+shift+a</kbd> opens the workmux dashboard instead.)

**omp palette.** `--omp` feeds `palettes/omp.json`, opened by the main palette's **omp** item. It lists every running `<session>:omp` across tmux sessions, with a green icon and `open`/`hidden` state: **This session** first (or a grey `not running · start in <cwd>` item that starts it), then **Running** for the other tmux sessions' agents, then a **Quit** item per session (`kill-session`).

**Needs:** `pj` and its dependencies, `jq`, tmux.

## ssh-tmux

```sh
ssh-tmux HOST [SESSION]   # SESSION defaults to main
```

`ssh -t HOST env LANG=$LANG TMUX_HOST_ACCENT=... tmux new-session -A -s SESSION \; set -g @tab-active-fg ... \; set -g @tab-active-bg ...` (`C.UTF-8` when `LANG` is unset): attach to the session or create it. Without `LANG` the remote tmux client is not UTF-8 and draws powerline glyphs as `_`. The accent and plate come from this machine's [`host-accent`](#host-accent), the colour [`ghostty-ssh`](#ghostty-ssh) tints the window with: a server this attach starts reads `TMUX_HOST_ACCENT` at config load, and the `set` commands recolour one already running, so tabs and glass match whatever the host runs. What `ghostty-ssh` windows run.

**Needs:** `ssh`; `tmux` on the host.

## tmux-sessions

```sh
tmux-sessions
tmux-sessions --new QUERY
tmux-sessions --dir DIR
tmux-sessions --ssh HOST
```

The source of the **Sessions** [tmux command palette](../terminal/tmux.md#command-palette) (`palettes/sessions.json`), which replaced tmux-sessionx. Open it with tmux `prefix o`, Ghostty <kbd>ctrl+shift+o</kbd> or <kbd>super+enter</kbd>, or the "Sessions" item in the main palette.

With no arguments it prints palette items as JSON, grouped by category:

| Group | Items | Action |
| --- | --- | --- |
| Sessions | Every session but the current one, the client's last session first. Attached ones have a green icon | `switch-client` |
| Windows | Every window of every session, as `<session>:<index> · <cwd>` | `switch-client` to that window |
| Tailnet, SSH | The literal `Host` aliases of `~/.ssh/config` (no `*`, `?`, `!` patterns) but this host, each icon in the host's [`host-accent`](#host-accent) colour: under Tailnet the ones whose `HostName` (`ssh -G`) is a Tailscale address (`100.64.0.0/10` or `*.ts.net`), under SSH the rest. Only in a local tmux: in one reached over ssh (`$SSH_CONNECTION` set) a Ghostty window would open on the remote machine, so there are none | `--ssh` |
| Zoxide | `zoxide query -l` | `--dir` |
| Config | Directories in `~/.config` that zoxide does not list, except `~/.config/chezmoi` (chezmoi's config and state) | `--dir` |
| Rename | One per session | `command-prompt` prefilled with the name |
| Kill | One per session except the current one | `kill-session` |

pj-palette's background task sessions (`@pj_task`) are left out. Sessions are targeted by id, since names may contain `:`.

**`--new QUERY`** is the palette's `query` item, the typed text listed after the matches. It switches to the session named QUERY if there is one. Otherwise it starts a session named QUERY in QUERY itself if that is a directory (via `--dir`), else in `zoxide query QUERY`'s match (QUERY's words are separate keywords), else in tmux's default directory. Typed text that matches nothing therefore lands on the `query` item, the same as sessionx's zoxide mode.

**`--ssh HOST`** runs [`ghostty-ssh HOST`](#ghostty-ssh) in the background and returns: a Ghostty window on HOST's tmux session `main`, with the host's tinted glass.

**`--dir DIR`** switches to, or starts in DIR, the session named after DIR's basename with dots removed (sessionx's rule).

**Needs:** tmux, `jq`, `zoxide`.

## workmux-palette

```sh
workmux-palette
workmux-palette --add BRANCH
workmux-palette --prompt
workmux-palette --popup DIR CMD…
workmux-palette --do DIR CMD…
```

The source of the **Workmux** [tmux command palette](../terminal/tmux.md#command-palette) (`palettes/workmux.json`) for [workmux](../tools/workmux.md). Open it with tmux `prefix w`, <kbd>ctrl+s</kbd> in a workmux sidebar pane, or the "Workmux" item in the main palette.

With no arguments it prints palette items as JSON, grouped by category:

| Group | Items | Action |
| --- | --- | --- |
| Agents | Every agent `workmux status --all --json` tracks in this tmux server: waiting (yellow), done (green), working (blue), then idle, most recent first. Title `<repo>/<handle>`, description status, time since the change, and the pane title | `switch-client` to the agent's pane |
| Worktrees: `<repo>` | The active pane's repo's worktrees (`workmux list --json`, main checkout left out): branch, open/closed, dirty, path. Open ones are green | `workmux open` (starts the session if closed) |
| New | **New worktree from a prompt**, when the pane is in a repo | `--prompt` in a popup: `gum write` for the task, then `workmux add -A -p TASK` (omp names the branch, see [workmux](../tools/workmux.md#branch-names)) |
| Workmux | **Dashboard** (new tab; also tmux `prefix S`, Ghostty <kbd>ctrl+shift+a</kbd>), **Sidebar** (toggle, on the left; also tmux `prefix W`, Ghostty <kbd>ctrl+shift+s</kbd>), **Last done** (`workmux last-done`) | |
| Close | One per open worktree | `workmux close`: ends the session, keeps worktree and branch |
| Merge | One per worktree | `workmux merge` in a popup |
| Remove | One per worktree | `workmux remove` in a popup (asks before deleting unmerged commits) |

**`--add BRANCH`** is the palette's `query` item: the typed text, listed after the matches, becomes `workmux add BRANCH` in the active pane's directory, so a branch name that matches nothing creates its worktree and session and switches to it.

**`--prompt`** is the New item's popup body. `gum write` takes the task: <kbd>enter</kbd> submits, <kbd>ctrl+j</kbd> inserts a newline, <kbd>ctrl+e</kbd> opens `$EDITOR`, <kbd>esc</kbd> cancels (the popup closes, nothing is created). An empty task does nothing.

**`--popup DIR CMD…`** runs CMD in DIR in a full-width popup below the tab bar ([`popup-full.sh`](../terminal/tmux.md#popups); argv form, so nothing is re-parsed by a shell or by tmux formats). The popup closes when CMD succeeds; on failure it shows `[exit N]` and waits for a key. **`--do DIR CMD…`** runs CMD in place and shows the last output line as a tmux message when it fails.

**Needs:** tmux, `jq`, `git`, `gum`, `workmux`.

## yays

```sh
yays <pkg>…
```

Arch: `sudo -v` first, then `yay -S --answerclean None --answerdiff None --answeredit None --noconfirm --sudoloop`, so the only prompt is the sudo password. `--noconfirm` takes pacman's defaults (proceed yes, removing a conflicting package no, which aborts). No arguments: usage, exit 2.

**Needs:** `yay`, `sudo`.

## yazi-nvim-open

```sh
yazi-nvim-open [vsplit|split|tabedit] <file>…
```

yazi's `edit` opener. When run inside a Neovim terminal (`$NVIM` set), each file's absolute path goes to the **host** Neovim through `nvim --server "$NVIM" --remote-expr 'v:lua.EditFromYazi(mode, path)'` (defined in the nvim config's `yazi_session.lua`). Outside Neovim it `exec`s a normal `nvim`, and the split modes do nothing. Set `YAZI_OPEN_TRACE=<file>` to log each call.

**Used by:** `yazi.toml` (the `edit` opener) and `keymap.toml` (<kbd>ctrl-v</kbd> vsplit, <kbd>ctrl-x</kbd> split). See [yazi](../tools/yazi.md).

**Needs:** `nvim`, `realpath`.
