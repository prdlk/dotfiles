# fish

The primary interactive shell — conf.d layout, environment, vi-mode key bindings, the cyberdream theme, completions, and every autoloaded function.

fish is the primary interactive shell. The config is split into autoloaded files: `conf.d/` for startup snippets, `functions/` for one function per file, `completions/` for completion scripts, and `themes/` for the color theme. `config.fish` runs last and holds the prompt and atuin setup.

| Source (repo) | Target |
| --- | --- |
| `dot_config/fish/config.fish` | `~/.config/fish/config.fish` |
| `dot_config/fish/conf.d/*.fish`, `conf.d/20-aliases.fish.tmpl` | `~/.config/fish/conf.d/` |
| `dot_config/fish/functions/*.fish` | `~/.config/fish/functions/` |
| `dot_config/fish/completions/*.fish` | `~/.config/fish/completions/` |
| `dot_config/fish/themes/cyberdream.theme` | `~/.config/fish/themes/cyberdream.theme` |

`dot_config/fish` is part of this repo (it used to be the [prdlk/fish](https://github.com/prdlk/fish) submodule); edit and commit it here. Only `20-aliases.fish.tmpl` is a template (rendered from `.chezmoidata/aliases.yaml`, written as a real file). chezmoi runs in symlink mode, so every other target is a symlink back into the source tree and edits to `~/.config/fish/...` land in the repo directly. `~/.config/fish/fish_variables` (universal variables, including the selected theme) is listed in `.chezmoiignore.tmpl` and stays local to each machine. `~/.config/fish/conf.d/secrets.fish` is local-only: it is listed in `.chezmoiignore.tmpl` and in the root `.gitignore`, and never committed.

## Installation

`fish` is in `.chezmoidata/packages.yaml` under `packages.tools` (pacman, Homebrew, or apt through the fish 4 PPA on Ubuntu); `.chezmoiscripts/run_onchange_before_10-packages.sh.tmpl` installs it. The tools that fish initializes (starship, zoxide, atuin, fzf, gum, yazi, television, mise) come from the same manifest, except eza, which is used when present but not installed by this repo; Bun is a global mise tool (`packages.shared.mise`) and rustup comes from [15-tools](../chezmoi/scripts.md#15-tools). The Go and Android toolchains are not in the manifest; fish initializes each one only if it is present.

## Startup order

fish sources `conf.d/*.fish` in name order and then `config.fish`. The numbered files load first:

| File | Purpose |
| --- | --- |
| `00-path.fish` | `PATH` entries and `PNPM_HOME` |
| `10-env.fish` | Non-secret environment, greeting, fzf colors |
| `20-aliases.fish` | Aliases (rendered from `aliases.yaml` as plain functions), clipboard aliases, `q`, typo guards |
| `30-ssh-agent.fish` | One ssh-agent shared across shells, with `id_ed25519` loaded |
| `40-tools.fish` | mise, television, zoxide |
| `50-terminal-title.fish` | tmux/screen window name from `$PWD` |
| `opencode-background-subagents.fish` | `OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS=true`, `OPENCODE_ENABLE_EXA=1` |
| `rustup.fish` | Sources `~/.cargo/env.fish` |
| `secrets.fish` | API credentials (names below) |

### 00-path.fish

Runs for every shell, including non-interactive ones, so scripts get the same `PATH`.

| Entry | Position |
| --- | --- |
| `~/.local/bin` | prepended first, so `40-tools.fish` finds a `mise` installed by `mise.run` (Ubuntu) |
| Homebrew's prefix (`brew shellenv fish`, macOS) | evaluated next |
| `~/.bun/bin`, `~/.cache/.bun/bin`, `~/.local/share/go/bin` | prepended |
| `~/.local/share/android-sdk/platform-tools`, `cmdline-tools/latest/bin`, `emulator` | prepended (ahead of the legacy AUR `/opt/android-sdk/tools`) |
| `$PNPM_HOME/bin` | prepended; `PNPM_HOME=~/.local/share/pnpm` |
| `~/.lmstudio/bin` | appended (LM Studio CLI) |

`~/.cargo/bin` comes from `rustup.fish`. `40-tools.fish` activates mise only when `mise` is on `PATH`.

### 10-env.fish

| Variable | Value |
| --- | --- |
| `fish_greeting` | empty (no greeting) |
| `FISH_BOTTOM_PROMPT` | `1` (`set -g`, not exported, so it never leaks into programs or the session) unless inherited: `FISH_BOTTOM_PROMPT=0 fish` opts out. `1` pins the prompt to the bottom row |
| `HSA_OVERRIDE_GFX_VERSION` | `11.5.0` (ROCm) |
| `ROCR_VISIBLE_DEVICES`, `HIP_VISIBLE_DEVICES` | `0` |
| `__EGL_VENDOR_LIBRARY_FILENAMES`, `VK_DRIVER_FILES` | Mesa's `50_mesa.json` and RADV's `radeon_icd.json`, only when `/dev/dri/by-path/pci-0000:c4:00.0-render` (the Strix Halo iGPU) exists. Keeps the session off the compute-only eGPU |
| `EGET_BIN` | `~/.local/bin` |
| `GHQ_ROOT`, `CODE_ROOT` | `~/Code` |
| `ANDROID_HOME`, `ANDROID_SDK_ROOT` | `~/.local/share/android-sdk` |
| `JAVA_HOME` | `/usr/lib/jvm/java-17-openjdk` when installed (Gradle/AGP builds) |
| `PI_BASH_NO_CI` | `1`: omp's bash tool stops exporting `CI=true` into agent shells (CI mode turns off Metro's file watching) |
| `GITEA_LOGIN` | `prad.codes` |
| `GITLAB_HOST` | `git.sonr.org` |
| `GITHUB_TOKEN` | `gh auth token`, unless already set and only if `gh` is logged in. The token is kept in `$XDG_RUNTIME_DIR/fish-gh-token` (tmpfs, mode 600, cleared at logout) with the mtime of gh's `hosts.yml`, so later shells skip the 20-40 ms `gh` call until a `gh auth` login, logout or switch rewrites that file |
| `FREE_ROUTER_PORT`, `FREE_ROUTER_API_KEY` | each `KEY=VALUE` line of `~/.config/free-router/env`, if it exists. The file is age-encrypted in the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/free-router.md), not here, so it only exists on Omarchy machines |
| `EDITOR`, `VISUAL` | `nvim` |
| `BROWSER` | `/usr/bin/brave-origin` if that binary exists |
| `CHROME_EXECUTABLE` | `/usr/bin/chromium` if it exists |
| `PUPPETEER_EXECUTABLE_PATH` | `~/.local/bin/chrome-headless-shell` |
| `ZEAL_DOCSETS` | the Zeal flatpak docset directory |
| `SHARP_IGNORE_GLOBAL_LIBVIPS` | `1` |
| `FZF_DEFAULT_OPTS` | cyberdream fzf theme (below) |

`GOPATH`/`GOBIN` are not set here. The comment explains why: mise's fish hook re-applies its `[env]` on every prompt, so Go paths are pinned in `~/.config/mise/config.toml`, and mise provides `GOROOT`. `~/.config/go/env` holds the same values for any `go` run outside a shell.

**~/.config/fish/conf.d/10-env.fish**

```fish
set -gx FZF_DEFAULT_OPTS "
  --height=~40%
  --layout=default
  --info=inline-right
  --border=rounded
  --prompt='  '
  --pointer='▶'
  --marker='✓'
  --color=fg:#ffffff,fg+:#ffffff,bg:-1,bg+:#3c4048
  --color=hl:#5ef1ff,hl+:#5ef1ff
  --color=info:#7b8496,header:#7b8496,border:#7b8496
  --color=prompt:#5ef1ff,pointer:#ffaecf,marker:#5eff6c,spinner:#f1ff5e
  --color=gutter:-1,query:#ffffff
"
```

### 20-aliases.fish

Rendered from `20-aliases.fish.tmpl`: the `.chezmoidata/aliases.yaml` aliases, then the fish-only ones (`vim`, `e.h`, `,,`, `..`, Bun). Each is written as the function `alias` would define (`function e --wraps 'nvim' --description 'alias e nvim'; nvim $argv; end`), without calling `alias`, which costs about 0.2 ms per alias at every start. Then:

- `cpy`/`pst`: `wl-copy`/`wl-paste` when `wl-copy` exists (Wayland; not defined on macOS).
- `q`: exits the shell. If `$YAZI_ID` is set and `ya` exists, it first runs `ya emit quit` so the yazi that spawned the shell quits too.
- Interactive only: `celar` and `claer` → `clear`, and `ls` → `eza --icons` when eza is installed. `clear` itself is not aliased, because an alias would shadow `functions/clear.fish`.

The full list is on the [Aliases](aliases.md) page. Edit the YAML (or the template for fish-only aliases), not the rendered file.

### 30-ssh-agent.fish

Interactive shells only. Without `SSH_AUTH_SOCK`, it sources `~/.ssh/agent.env.fish` and checks that the recorded agent is alive: its socket exists and `/proc/$SSH_AGENT_PID/comm` reads `ssh-agent` (no process is started for this; without `/proc`, as on macOS, it runs `ssh-add -l`, where exit 2 means no agent). Otherwise it starts `ssh-agent -c`, rewrites its csh `setenv` lines into `set -gx`, saves them to `~/.ssh/agent.env.fish`, and sources the file. An `SSH_AUTH_SOCK` provided from outside (systemd unit, forwarding, keyring) is left alone.

Then, with any agent, a background `sh` adds `~/.ssh/id_ed25519` (`ssh-add -q`; no passphrase, so nothing is asked) when the agent holds no identities (`ssh-add -l` exit 1). The prompt does not wait for it; `AddKeysToAgent` in `~/.ssh/config` covers a connection made before it finishes.

### 40-tools.fish

- mise, every shell. `MISE_FISH_AUTO_ACTIVATE` is set to `0` first, so Arch's `vendor_conf.d/mise-activate.fish` does not activate it a second time.
  - Interactive shell under an already activated environment (`__MISE_SESSION` and `__MISE_ORIG_PATH` inherited, as from the desktop session's login shell): sources a cached `mise activate fish` (made in a clean environment, minus its `PATH` lines and its forced hook-env), then runs `__mise_env_eval`, so `mise hook-env` can keep the inherited state when nothing changed.
  - Any other interactive or login shell: `mise activate fish | source`.
  - Scripts (neither): nothing under an activated environment, whose `PATH` already has the tools; otherwise the shims directory is prepended (what `mise activate fish --shims` prints), with no hook-env run.
- Interactive only, in order:
  1. Print `~/.local/state/quickshell/user/generated/terminal/sequences.txt` if present. These are escape sequences that apply wallpaper-generated Material You terminal colors from quickshell.
  2. `tv init fish` (television) and `zoxide init fish`, through the [init cache](#startup-speed), each only if installed.

starship and atuin are initialized later, in `config.fish`; atuin comes after tv so it keeps <kbd>ctrl-r</kbd>.

### 50-terminal-title.fish

Interactive shells inside tmux or screen (`TMUX` or `STY` set) only. Defines `terminal_title`, which runs on every `PWD` change and prints `ESC k <prompt_pwd> ESC \`. That sequence sets the tmux or screen window name. `functions/fish_title.fish` sets the regular terminal title.

### pnpm helpers

pnpm workspace helpers, one autoloaded file each in `functions/`. `__pnpm_pick_pkg` lists workspace packages with `pnpm m ls --depth -1 --json | jq`, and you pick one with `gum filter`.

| Function | Does |
| --- | --- |
| `pnpmf <deps…>` | Pick a package, then `pnpm --filter <pkg> add <deps>` inside a `gum spin` |
| `pnpmfd <deps…>` | Same with `add -D` |
| `pnpmfr <deps…>` | `pnpm --filter <pkg> remove <deps>` |
| `pnpmfw` | Pick a target package and a sibling, then `pnpm --filter <pkg> add <sibling> --workspace` |
| `pnpmfx` | Pick a package, then pick one of its `package.json` scripts with `gum filter` and run it |

### secrets.fish

Exports credentials as global variables. It is age-encrypted in the repo (`dot_config/fish/conf.d/encrypted_private_secrets.fish.age`) and written, mode 600, only on machines that got the [master password](../chezmoi/config.md#master-password) at `chezmoi init`; elsewhere it is absent and fish starts without it. Edit it with `chezmoi edit ~/.config/fish/conf.d/secrets.fish`.

Set: `INCEPTION_API_KEY`, `OPENCODE_GO_API_KEY`, `OPENROUTER_API_KEY` (Neovim completion providers), `CEREBRAS_API_KEY`, and `TYPESAFE_API_KEY`. Commented out, for machines that need them: `PGDATABASE` (local Postgres connection string), `GITLAB_TOKEN`, `OPPER_API_KEY`, `OPENAI_API_KEY`, `GROQ_API_KEY`, `WEBAWESOME_NPM_TOKEN`, `TAVILY_API_KEY`, `FINANCIAL_DATASETS_API_KEY`, `PIMLICO_API_KEY`, `WAKATIME_API_KEY`, `LINEAR_CLI_PROFILE`, `LINEAR_API_KEY`, `LINEAR_TEAM_ID`.

## config.fish

Interactive shells only (scripts return at the top). It holds the prompt and history setup:

1. **Vi mode.** `set -g fish_key_bindings fish_vi_key_bindings`, before the first prompt, so fish loads the vi bindings once and then runs `fish_user_key_bindings` on top.
2. **Starship with transient prompt.** `starship_transient_prompt_func` renders `starship module character` and `starship_transient_rprompt_func` renders `starship module time`. Then `starship init fish --print-full-init` is sourced through the [init cache](#startup-speed) and `enable_transience` runs, so past prompts collapse to `❯` with the time on the right. See [Starship](starship.md).
3. **Bottom-pinned prompt.** With `FISH_BOTTOM_PROMPT=1`, `printf '\e[%d;1H' $LINES` moves the cursor to the last row. `10-env.fish` sets `1` by default, so the prompt sits at the bottom; start fish with `FISH_BOTTOM_PROMPT=0` to keep it at the top.
4. **atuin.** `ATUIN_SESSION` is set first by `_atuin_uuid` (under the same condition atuin's init uses), then `atuin init fish` is sourced through the init cache. See [atuin](atuin.md).
5. `bind "?" _atuin_ai_question_mark`: the binding `atuin ai init fish` used to emit (atuin 18.21 removed that command); the function is `functions/_atuin_ai_question_mark.fish`.

## Startup speed

A new shell should not wait on other programs. What startup still runs, and what it avoids:

| Avoided | How |
| --- | --- |
| `starship`, `atuin`, `tv`, `zoxide` printing their init scripts | `functions/_cached_source.fish` keeps each output in `~/.cache/fish/init/` and sources the file. The first line of each file is its key: the command line, the binary's path and mtime, and the mtimes of the `-d` files (atuin's and television's `config.toml`, mise's config files). Any change regenerates it; `rm -r ~/.cache/fish/init` forces it |
| `atuin uuid` | `functions/_atuin_uuid.fish` builds the UUIDv7 in fish, its time the shell's start from `/proc`; it runs `atuin uuid` where there is no `/proc` |
| `gh auth token` | the runtime-dir token cache in [10-env.fish](#10-envfish) |
| `ssh-add -l` | the `/proc` agent check and the background key load in [30-ssh-agent.fish](#30-ssh-agentfish) |
| `mise activate` (and a second activation from the Arch package) | [40-tools.fish](#40-toolsfish) |
| `alias` | plain function definitions in [20-aliases.fish](#20-aliasesfish) |
| loading every function | the `pnpm*` helpers and `_atuin_ai_question_mark` are autoloaded on first use |

Still run at every interactive start: `mise hook-env` (about 8 ms when mise sees changed state, 2 ms otherwise), the theme fish itself loads (`fish_config theme choose default --no-override`, 3 ms), and starship for the first prompt. A new terminal reaches its first prompt in about 25 ms; `fish -c true` takes about 7 ms.

## Key bindings

fish runs in **vi mode** (`fish_key_bindings` is `fish_vi_key_bindings`, set in `config.fish`). fish loads the vi bindings, then `functions/fish_user_key_bindings.fish` adds custom binds in both `insert` and `default` (normal) modes, so they work in either mode. Visual mode is off: the preset `v` bind in normal mode (the only way into it) is erased, so `v` does nothing.

| Key | Action |
| --- | --- |
| <kbd>ctrl-e</kbd> | `_tv_inline git-files`, then repaint: pick a file in the repo and open it in nvim ([television](../tools/television.md#git-files)) |
| <kbd>ctrl-f</kbd> | `yy`: yazi, then cd to the directory yazi exited in |
| <kbd>ctrl-b</kbd> | `purple`, then repaint (an external command; this repo does not provide it) |
| <kbd>ctrl-y</kbd> | `clip-last`: re-run the last command and copy its output |
| <kbd>ctrl-o</kbd> | `_gho_bind`: `gho` (pick a ghq repo or Obsidian vault from the `ghq-repos` cable and cd into it), then repaint |
| <kbd>ctrl-p</kbd> | `_pj_bind`: `pj`, the task runner on the `pj` cable ([Scripts](scripts.md#pj)), then repaint |
| <kbd>ctrl-a</kbd> | `omp-continue`, then repaint: nvim restores this worktree's session with `omp --continue` in a pane below it and the treemux file tree on the right, in tmux, then zooms the omp pane ([Scripts](scripts.md#omp-continue)). zsh's <kbd>ctrl-a</kbd> runs [`omp-session`](scripts.md#omp-session) instead |
| <kbd>ctrl-n</kbd> | `omp`, then repaint: always a new omp session |
| <kbd>ctrl-w</kbd> | `atuin ai inline`: natural-language command overlay |
| <kbd>ctrl-z</kbd> | `_jobs_bind`: with one background job, `fg` it; with several, pick one from the `jobs` cable ([television](../tools/television.md#jobs)) and `fg` that; with none, nothing. While a job holds the terminal, ctrl-z is still the tty's suspend, so the key toggles suspend and resume |
| <kbd>ctrl-g</kbd> | `lazygit` |
| <kbd>down</kbd> | `_pj_bind_down`: opens the `pj` cable on an idle, empty prompt, otherwise fish's `down-or-search` |
| <kbd>right</kbd> | `_omp_bind_right`: starts `omp` (a new session) in this terminal on an idle, empty prompt, otherwise fish's `forward-char` (cursor right, or accept the autosuggestion at the end of the line) |
| <kbd>ctrl-c</kbd> | Clears the command line, runs `clear` (screen and kitty scrollback), repaints |
| <kbd>ctrl-q</kbd> | `exit` |

Bindings added by tool init scripts:

| Key | Mode | Action | Source |
| --- | --- | --- | --- |
| <kbd>ctrl-r</kbd> | default and insert | `_atuin_search` | `atuin init fish` |
| <kbd>up</kbd> | default and insert | `_atuin_bind_up` (atuin history, directory filter) | `atuin init fish` |
| <kbd>?</kbd> | default (vi normal) | `_atuin_ai_question_mark`: on an empty buffer, opens `atuin ai inline` | `config.fish` |
| <kbd>ctrl-t</kbd> | insert | `tv_smart_autocomplete` | `tv init fish` |

`_pj_bind_down` hands the key to `down-or-search` when the buffer is non-empty, the completion pager is open, or history search is active. Otherwise it runs `_pj_bind --quiet` (`PJ_QUIET=1`), so pressing down outside a project does nothing and prints no error.

The pickers run `tv --inline`, which opens on the line below the prompt and leaves the cursor there when it exits. The wrappers put the prompt back before `commandline -f repaint`, writing the cursor moves to `/dev/tty`:

| Wrapper | Runs | Then |
| --- | --- | --- |
| `_tv_inline ARGS` | `tv ARGS --inline` | `\033[A` (cursor up), returns tv's status |
| `_gho_bind` | `gho` | `\033[A` if the cwd did not change; `\n` after a cd, so the prompt lands below onefetch |
| `_pj_bind [--quiet]` | `pj` with `PJ_STATE` set to a temp file | `\033[A` for `open` (cancelled) or empty (no task sources); `\n` for `ran` (the task printed output) |
| `_jobs_bind` | `fg` of the only job, or `jobs` with `TV_JOBS` set to a temp file holding the job table | `\033[A` (via `_tv_inline`) when the picker is cancelled |

`_jobs_bind` runs `fg` by replacing the command line with ` __jobs_bind_fg <id>` (leading space: kept out of history) and executing it, not from inside the binding. A binding runs while fish's reader still owns the terminal with extended keys on, so a job started with `&` that had never held the terminal got ctrl-z and ctrl-c as escape sequences instead of signals. `__jobs_bind_fg` erases the echoed prompt line (`\033[A\033[2K` on `/dev/tty`) and runs `fg` with its "Send job … to foreground" message sent to `/dev/null`, so resuming leaves nothing on screen. Text already typed is put back at the next prompt by a one-shot `fish_prompt` handler.

zsh and bash bind <kbd>ctrl-o</kbd>, <kbd>ctrl-e</kbd>, <kbd>ctrl-p</kbd>, <kbd>down</kbd>, and <kbd>ctrl-t</kbd> the same way ([bash and zsh](bash-zsh.md)). Inside television, <kbd>ctrl-e</kbd> runs the channel's `edit` action and <kbd>ctrl-h</kbd> its `goto_parent_dir` action (`~/.config/television/config.toml`). The config and cables are on the [television](../tools/television.md) page.

> [!NOTE]
> Under kitty, <kbd>ctrl-g</kbd> (lazygit overlay), <kbd>ctrl-y</kbd> (yazi split), and <kbd>ctrl-h/j/k/l</kbd> (split navigation) are mapped in `kitty.conf` and never reach fish. The fish binds for those keys only apply in other terminals. See [kitty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/kitty.md).

The prompt shows `❮` in green in vi normal mode (starship's `vimcmd_symbol`).

## Theme

`themes/cyberdream.theme` is a fish theme file with colors from [cyberdream.nvim](https://github.com/scottmckendry/cyberdream.nvim) and preferred background `#16181a`. The repo ships the file but does not select it. The active theme is stored in `fish_variables`, which chezmoi ignores, so pick it once per machine with `fish_config theme save cyberdream`.

| Variable | Color |
| --- | --- |
| `fish_color_normal` | `#ffffff` |
| `fish_color_command` | `#5ef1ff` |
| `fish_color_param`, `fish_color_escape` | `#ffaecf` |
| `fish_color_keyword`, `fish_color_host` | `#5eff6c` |
| `fish_color_quote`, `fish_color_option`, `fish_color_host_remote` | `#f1ff5e` |
| `fish_color_redirection`, `fish_color_operator` | `#5ea1ff` |
| `fish_color_end` | `#bd5eff` |
| `fish_color_comment`, `fish_color_gray`, `fish_color_autosuggestion` | `#7b8496` |
| `fish_color_error`, `fish_color_cancel`, `fish_color_status` | `#ff6e5e` |
| `fish_color_selection`, `fish_color_search_match` | background `#3c4048` |
| `fish_color_cwd` | `#ffbd5e` |
| `fish_color_user` | `#5ef5d2` |
| `fish_pager_color_progress`, `fish_pager_color_description` | `#7b8496` |
| `fish_pager_color_prefix` | `#5ea1ff` |
| `fish_pager_color_completion` | `#ffffff` |

`FZF_DEFAULT_OPTS` in `10-env.fish` uses the same palette.

## Completions

| File | Command | Mechanism |
| --- | --- | --- |
| `ghn.fish` | `ghn` | First argument: `<org>/` for every prad.codes and github.com org from `ghn --orgs`, cached in `$__ghn_orgs_cache` for the shell's lifetime |
| `grok.fish` | `grok` | Static clap-style completion script (global options, subcommands) |
| `mise.fish` | `mise` | `mise completion fish \| source` (generated at load time) |
| `omp.fish` | `omp` | `omp completions fish \| source` (generated at load time) |

## Functions

Every file in `functions/` is autoloaded by name. Only helpers that must change the shell's own directory or read its history, fish-specific hooks, and the key-binding handlers stay functions; see [Scripts](scripts.md#why-some-helpers-are-shell-functions). Everything else is a script in `~/.local/bin`, the same in every shell: `ai`, `gtm`, `hermes`, `omp-continue` ([Scripts](scripts.md)), and `cp-appid` from the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/scripts.md#cp-appid).

| Function | Purpose |
| --- | --- |
| `_gho_bind` | <kbd>ctrl-o</kbd> handler: `gho`, then cursor fix and repaint (see [Key bindings](#key-bindings)) |
| `_pj_bind` | <kbd>ctrl-p</kbd> handler: `pj` with `PJ_STATE`, then cursor fix and repaint. `--quiet` sets `PJ_QUIET=1` |
| `_jobs_bind` | <kbd>ctrl-z</kbd> handler: `fg` the only job or pick one from the `jobs` cable (see [Key bindings](#key-bindings)) |
| `_pj_bind_down` | Down-arrow handler: `_pj_bind --quiet` on an empty idle prompt, else `down-or-search` |
| `_omp_bind_right` | Right-arrow handler: `omp` on an empty idle prompt, else `forward-char` |
| `_tv_inline` | `tv $argv --inline`, then moves the cursor up one line on `/dev/tty` |
| `c` | `clear` with no argument, `cd <dir>` with one |
| `cd` | `builtin cd`. If that fails, `zoxide query` the argument. Every successful cd is recorded with `zoxide add` |
| `clear` | Prints `ESC[2J ESC[3J ESC[1;1H` to clear the screen and kitty scrollback, then re-pins the prompt with `printf` (not `tput`) if `FISH_BOTTOM_PROMPT=1`. Falls back to `command clear` when not interactive |
| `clip-last` | Re-runs `$history[1]`, pipes the output to `cpy`, and sends a `notify-send` notification |
| `fish_title` | Terminal title: `prompt_pwd`, or `<host (10 chars)>:<pwd>` over SSH |
| `fish_user_key_bindings` | The custom binds above, on top of vi mode |
| `ghg <repo>` | `ghg-clone <repo>` (ghq get), cd into the clone, `clear`, `onefetch` |
| `ghn <org>/<name>` | Runs `~/.local/bin/ghn` to create and clone a private repo, then cds into it. <kbd>Tab</kbd> completes the org |
| `gho` | `tv ghq-repos --inline` (repo/vault picker); returns if nothing was picked, else cds into the result, `clear`, and `onefetch` inside git repos |
| `y` | yazi with `--cwd-file`, then cd to the directory yazi exited in |
| `yy` | Same as `y`. Used by the <kbd>ctrl-f</kbd> bind |

Other functions: `_cached_source` and `_atuin_uuid` ([Startup speed](#startup-speed)), `_atuin_ai_question_mark` (the <kbd>?</kbd> bind), and the [pnpm helpers](#pnpm-helpers). Defined inside `conf.d/` and `config.fish` rather than `functions/`: the aliases and `q` (20-aliases), `terminal_title` (50-terminal-title), and `starship_transient_prompt_func` and `starship_transient_rprompt_func` (config.fish).
