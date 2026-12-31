# fish

The fish config: `~/.config/fish` from `dot_config/fish`. fish is the main interactive shell and the login shell (init [step 5](init.md#fish-login-shell)).

| Source | Target |
| --- | --- |
| `dot_config/fish/config.fish` | `~/.config/fish/config.fish` |
| `dot_config/fish/conf.d/*.fish`, `20-aliases.fish.tmpl`, `encrypted_private_secrets.fish.age` | `~/.config/fish/conf.d/` |
| `dot_config/fish/functions/*.fish` | `~/.config/fish/functions/` |
| `dot_config/fish/completions/*.fish` | `~/.config/fish/completions/` |
| `dot_config/fish/themes/cyberdream.theme` | `~/.config/fish/themes/cyberdream.theme` |

All targets are symlinks, except `20-aliases.fish` (template) and `secrets.fish` (encrypted). `fish_variables` is ignored and stays local.

## Startup order

fish sources `conf.d/*.fish` in name order, then `config.fish`.

| File | Contents |
| --- | --- |
| `00-path.fish` | `PATH` and `PNPM_HOME`, for every shell |
| `10-env.fish` | Environment variables |
| `20-aliases.fish` | [Aliases](aliases.md), rendered as plain functions |
| `30-ssh-agent.fish` | One ssh-agent for all shells |
| `40-tools.fish` | mise, fzf, zoxide |
| `50-terminal-title.fish` | tmux or screen window name |
| `opencode-background-subagents.fish` | `OPENCODE_EXPERIMENTAL_BACKGROUND_SUBAGENTS=true`, `OPENCODE_ENABLE_EXA=1` |
| `rustup.fish` | Sources `~/.cargo/env.fish` |
| `secrets.fish` | API keys |

### 00-path.fish

| Entry | Order |
| --- | --- |
| `~/.local/bin` | First, so `40-tools.fish` finds a mise from `mise.run` |
| Homebrew (`brew shellenv fish`: `/opt/homebrew`, `/usr/local` on macOS, `/home/linuxbrew/.linuxbrew` on Linux; the first that exists) | Next |
| `~/.bun/bin`, `~/.cache/.bun/bin`, `~/.local/share/go/bin` | Prepended |
| `~/.atuin/bin` | Prepended, only if the directory exists (atuin's own installer) |
| `~/.local/share/android-sdk/platform-tools`, `cmdline-tools/latest/bin`, `emulator` | Prepended, before the AUR `/opt/android-sdk/tools` |
| `$PNPM_HOME/bin` | Prepended; `PNPM_HOME=~/.local/share/pnpm` |

### 10-env.fish

| Variable | Value |
| --- | --- |
| `fish_greeting` | Empty |
| `FISH_BOTTOM_PROMPT` | `0` unless inherited; `1` keeps the prompt on the bottom row |
| `HSA_OVERRIDE_GFX_VERSION` | `11.5.0` (ROCm) |
| `ROCR_VISIBLE_DEVICES`, `HIP_VISIBLE_DEVICES` | `0` |
| `__EGL_VENDOR_LIBRARY_FILENAMES`, `VK_DRIVER_FILES` | Mesa `50_mesa.json` and RADV `radeon_icd.json`, only if `/dev/dri/by-path/pci-0000:c4:00.0-render` (the Strix Halo iGPU) exists |
| `EGET_BIN` | `~/.local/bin` |
| `GHQ_ROOT`, `CODE_ROOT` | `~/Code` |
| `ANDROID_HOME`, `ANDROID_SDK_ROOT` | `~/.local/share/android-sdk` |
| `JAVA_HOME` | `/usr/lib/jvm/java-17-openjdk`, if installed |
| `PI_BASH_NO_CI` | `1`: omp's bash tool does not export `CI=true` |
| `GITEA_LOGIN` | `prad.codes` |
| `GITLAB_HOST` | `git.sonr.org` |
| `GITHUB_TOKEN` | `gh auth token`, if not set and gh is logged in. Cached in `$XDG_RUNTIME_DIR/fish-gh-token` (mode 600) with the mtime of gh's `hosts.yml`. |
| `FREE_ROUTER_PORT`, `FREE_ROUTER_API_KEY` | From `~/.config/free-router/env`, if it exists (desktop layer only) |
| `EDITOR`, `VISUAL` | `nvim` |
| `BROWSER` | `/usr/bin/brave-origin`, if it exists |
| `CHROME_EXECUTABLE` | `/usr/bin/chromium`, if it exists |
| `PUPPETEER_EXECUTABLE_PATH` | `~/.local/bin/chrome-headless-shell` |
| `ZEAL_DOCSETS` | The Zeal flatpak docset directory |
| `SHARP_IGNORE_GLOBAL_LIBVIPS` | `1` |
| `FZF_DEFAULT_OPTS` | Rounded border, `▶` pointer, `✓` marker, cyberdream colors, no background |
| `FZF_CTRL_T_OPTS` | Preview: `eza --tree --level 2` for a directory, else `bat -n` |
| `FZF_ALT_C_OPTS` | Preview: `eza --tree --level 2` |

`GOPATH` and `GOBIN` are not set here: `~/.config/mise/config.toml` sets them, and mise sets `GOROOT`. `~/.config/go/env` has the same values for `go` outside a shell.

### 30-ssh-agent.fish

Interactive shells only. An `SSH_AUTH_SOCK` from outside stays as it is.

1. Without `SSH_AUTH_SOCK`, it sources `~/.ssh/agent.env.fish`. The agent is alive if its socket exists and `/proc/$SSH_AGENT_PID/comm` is `ssh-agent` (without `/proc`: `ssh-add -l` exit 2 means no agent).
2. If no agent is alive, it starts `ssh-agent -c`, writes the variables to `~/.ssh/agent.env.fish`, and sources that file.
3. If the agent has no identities (`ssh-add -l` exit 1), a background `sh` runs `ssh-add -q ~/.ssh/id_ed25519`. The key has no passphrase.

### 40-tools.fish

- mise, every shell. `MISE_FISH_AUTO_ACTIVATE=0` stops the second activation from Arch's `vendor_conf.d/mise-activate.fish`.
  - Interactive shell with inherited `__MISE_SESSION` and `__MISE_ORIG_PATH`: a cached `mise activate fish` (without its `PATH` lines), then `__mise_env_eval`.
  - Other interactive or login shell: `mise activate fish | source`.
  - Script: nothing under an activated environment; else the shims directory goes first on `PATH`.
- Interactive only:
  1. Prints `~/.local/state/quickshell/user/generated/terminal/sequences.txt` if it exists (quickshell wallpaper colors).
  2. `fzf --fish` and `zoxide init fish` through the [init cache](#init-cache), each only if installed.

### 50-terminal-title.fish

Inside tmux or screen (`TMUX` or `STY` set), `terminal_title` runs on every `PWD` change and prints `ESC k <prompt_pwd> ESC \`. `functions/fish_title.fish` sets the terminal title.

### secrets.fish

Source: `dot_config/fish/conf.d/encrypted_private_secrets.fish.age`. chezmoi writes it (mode 600) only with the age key. Edit it with `chezmoi edit ~/.config/fish/conf.d/secrets.fish`.

- Set: `INCEPTION_API_KEY`, `OPENCODE_GO_API_KEY`, `OPENROUTER_API_KEY`, `CEREBRAS_API_KEY`, `TYPESAFE_API_KEY`.
- In comments: `PGDATABASE`, `GITLAB_TOKEN`, `OPPER_API_KEY`, `OPENAI_API_KEY`, `GROQ_API_KEY`, `WEBAWESOME_NPM_TOKEN`, `TAVILY_API_KEY`, `FINANCIAL_DATASETS_API_KEY`, `PIMLICO_API_KEY`, `WAKATIME_API_KEY`, `LINEAR_CLI_PROFILE`, `LINEAR_API_KEY`, `LINEAR_TEAM_ID`.

## config.fish

Interactive shells only, in this order:

1. `set -g fish_key_bindings fish_vi_key_bindings`.
2. Starship with transient prompt: `starship_transient_prompt_func` (`starship module character`) and `starship_transient_rprompt_func` (`starship module time`). With `SSH_CONNECTION` set, `STARSHIP_CONFIG` points at `~/.config/starship-ssh.toml` ([Starship](starship.md#shell-integration)). Then `starship init fish --print-full-init` through the init cache, and `enable_transience`.
3. With `FISH_BOTTOM_PROMPT=1`, `printf '\e[%d;1H' $LINES` moves the cursor to the last row.
4. `_atuin_uuid` sets `ATUIN_SESSION`, then `atuin init fish` through the init cache.
5. `bind "?" _atuin_ai_question_mark` (default mode, which is vi normal mode).

## Init cache

`functions/_cached_source.fish` keeps the output of `starship init`, `atuin init`, `fzf --fish` and `zoxide init` in `~/.cache/fish/init/`. The first line of each file is its key. The key holds the command, the binary path and mtime, and the mtimes of the `-d` files (atuin's `config.toml`, mise's config files). A changed key makes a new file. To clear the cache, run `rm -r ~/.cache/fish/init`.

## pnpm helpers

`__pnpm_pick_pkg` lists workspace packages (`pnpm m ls --depth -1 --json | jq`) in `gum filter`.

| Function | Does |
| --- | --- |
| `pnpmf <deps…>` | `pnpm --filter <pkg> add <deps>` in a `gum spin` |
| `pnpmfd <deps…>` | Same with `add -D` |
| `pnpmfr <deps…>` | `pnpm --filter <pkg> remove <deps>` |
| `pnpmfw` | `pnpm --filter <pkg> add <sibling> --workspace` |
| `pnpmfx` | Runs a `package.json` script of the picked package |

## Completions

| File | Command | Source |
| --- | --- | --- |
| `ghn.fish` | `ghn` | `<org>/` from `ghn --orgs`, cached in `$__ghn_orgs_cache` for the shell |
| `grok.fish` | `grok` | Static |
| `mise.fish` | `mise` | `mise completion fish \| source` |
| `omp.fish` | `omp` | `omp completions fish \| source` |

## Functions

| Function | Purpose |
| --- | --- |
| `c` | `clear` with no argument, `cd <dir>` with one |
| `cd` | `builtin cd`; if that fails, `zoxide query` the argument. Records each cd with `zoxide add`. |
| `clear` | Prints `ESC[2J ESC[3J ESC[1;1H` (screen and kitty scrollback), then puts the prompt back at the bottom if `FISH_BOTTOM_PROMPT=1` |
| `clip-last` | Runs `$history[1]` again, sends the output to `cpy`, and shows a `notify-send` notification |
| `fish_title` | `prompt_pwd`, or `<host (10 chars)>:<pwd>` over SSH |
| `fish_user_key_bindings` | The [key bindings](keybindings.md) |
| `git-active [-d days] [-n limit] [-c]` | The `origin` URLs of the git repos under `$HOME` with the most commits by you (each repo's `user.name` or `user.email`, all branches, no merges) in the last 30 days, top 20, most first. `-c` prefixes each with its count. Clones of one repo count once (https or ssh URL, with or without `.git`). Skips `.cache`, `node_modules`, `.cargo`, `.rustup`, `go/pkg`, mise's installs, the Trash and `~/Library`. |
| `ghg <repo>` | `ghg-clone <repo>`, cd into the clone, `clear`, `onefetch` |
| `ghn <org>/<name>` | `~/.local/bin/ghn`, then cd into the new repo |
| `gho` | `pick ghq-repos`, cd into the result, `clear`, `onefetch` in git repos |
| `y`, `yy` | yazi with `--cwd-file`, then cd to the last yazi directory |
| `_gho_bind`, `_pj_bind [--quiet]`, `_pj_bind_down`, `_omp_bind_right`, `_jobs_bind` | Key handlers. See [Pickers](../explanation/pickers.md#prompt-redraw). |
| `_cached_source`, `_atuin_uuid` | [Init cache](#init-cache); `ATUIN_SESSION` without a run of `atuin uuid` |
| `_atuin_ai_question_mark` | The <kbd>?</kbd> key. See [atuin](atuin.md#ai-inline). |

`conf.d/` and `config.fish` also define `q`, the alias functions, `terminal_title`, and the two starship transient functions.
