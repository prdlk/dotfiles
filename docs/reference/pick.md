# pick

`~/.local/bin/pick` (source `dot_local/bin/executable_pick`) is a bash script with every fzf picker. For the design, see [Pickers](../explanation/pickers.md).

```sh
pick [ghq-repos | git-files | files | pj FILE [HEADER] | omp-sessions | jobs FILE | agents | obsidian | kitty-days]
```

`pick` with no argument lists the pickers. An unknown argument prints the usage and exits 2. In the `pick` menu, `ghq-repos` starts `$SHELL` in the picked directory and `pj` runs `pj`.

| Command | Lists | Opened by |
| --- | --- | --- |
| [`pick ghq-repos`](#ghq-repos) | ghq repos or Obsidian vaults | <kbd>ctrl-o</kbd> (`gho`), yazi <kbd>Ctrl</kbd>+<kbd>g</kbd> |
| [`pick git-files`](#git-files) | Files of the current repo | <kbd>ctrl-e</kbd> in zsh and bash |
| [`pick files`](#files) | Files and directories below the cwd | yazi <kbd>Ctrl</kbd>+<kbd>t</kbd> |
| [`pick pj FILE [HEADER]`](#pj) | pj task records | <kbd>ctrl-p</kbd>, <kbd>down</kbd> on an empty prompt |
| [`pick omp-sessions`](#omp-sessions) | omp sessions of this repo | zsh <kbd>ctrl-a</kbd> (`omp-session`) |
| [`pick jobs FILE`](#jobs) | fish background jobs | fish <kbd>ctrl-z</kbd> with two or more jobs |
| [`pick agents`](#agents) | Agent CLIs on `PATH` | The `pick` menu |
| [`pick obsidian`](#obsidian) | Obsidian vaults | The `pick` menu |
| [`pick kitty-days`](#kitty-days) | Saved kitty day sessions | The `pick` menu |

## Options

Every picker passes these options to fzf. They override `FZF_DEFAULT_OPTS`.

| Option | Value |
| --- | --- |
| Height | `--height=${PICK_HEIGHT:-60%}`, `--min-height=12` (inline, below the prompt) |
| Layout | `--layout=reverse`, `--border=none`, `--info=inline-right`, prompt `❯`, pointer `▶`, marker `✓`, `--cycle` |
| Preview | Right, 50%; below the list when the terminal has fewer than 50 columns |
| Order | `--tiebreak=index`, so the input order (from `mtime-sort`) wins among equal matches |
| Colors | cyberdream, `bg:-1` (no background). See [Theme](theme.md). |

Records are tab-separated. fzf shows and matches field 1. Bind and preview commands run under `bash -c` (`--with-shell`).

`PICK_HEIGHT=100%` fills the terminal. **Needs:** fzf 0.60 or later (`--accept-nth`), `bash`, `perl` (for `mtime-sort`).

## Keys

| Key | Action |
| --- | --- |
| <kbd>ctrl-o</kbd> | Show or hide the preview |
| <kbd>shift-up</kbd> / <kbd>shift-down</kbd> | Scroll the preview one line |
| <kbd>pgup</kbd> / <kbd>pgdn</kbd> | Scroll the preview half a page |
| <kbd>ctrl-s</kbd> | Change the source (`ghq-repos`, `git-files`) |
| <kbd>esc</kbd> | Cancel |

## ghq-repos

| Source (<kbd>ctrl-s</kbd>) | Entries | Order |
| --- | --- | --- |
| `repos` (default) | `ghq list`, plus `~/.local/share/chezmoi` as `github.com/prdlk/dotfiles` and `~/.config/nvim` as `github.com/prdlk/nvim` | `mtime-sort --repo` |
| `vaults` | Directories with `.obsidian` in `~/Documents/Obsidian` (depth 3) | `mtime-sort` |

Preview (<kbd>ctrl-f</kbd> changes it): `graph` (`git log --graph --all`, 300 commits) or `onefetch --no-art`. A directory that is not a repo shows `eza --tree --level 2`.

| Key | Action |
| --- | --- |
| <kbd>enter</kbd> | Print the path |
| <kbd>ctrl-e</kbd> | Close and run `nvim .` in the directory |
| <kbd>ctrl-b</kbd> | `gop` in the directory; the picker stays open |
| <kbd>ctrl-g</kbd> | `lazygit log`; quit lazygit to go back |

**Needs:** `ghq`, `fd`, `git`, `eza`, `onefetch`, `lazygit`, `gop`, `nvim`.

## git-files

Sources: `tracked` (default; `git ls-files` from the toplevel, or `fd -t f` outside a repo) and `all` (`fd -t f -H -E .git`), both through `mtime-sort`. Preview: `bat -n` with `BAT_THEME=ansi`. <kbd>tab</kbd> marks files. <kbd>enter</kbd> opens the marked files (or the current file) in `nvim`. **Needs:** `git`, `fd`, `bat`, `nvim`.

## files

Every file and directory below the cwd, hidden ones included, without `.git` (`fd -H -E .git`), in `fd` order. Preview: `eza --tree --level 2` or `bat -n`. <kbd>enter</kbd> prints the relative path. **Needs:** `fd`, `eza`, `bat`.

## pj

Reads the [`pj`](scripts.md#pj) records from FILE; HEADER is the project root. The preview runs `pj --preview`. <kbd>enter</kbd> prints a newline and runs `pj --run`. Rows show the tool (`npm`, `make`, `just`, `mise`, `py`, …), so you can filter by tool name. A directory column shows when more than one project has tasks.

## omp-sessions

Source: `omp-session --list`, newest first. Type a branch name to filter. The preview runs `omp-session --preview`.

| Key | Action |
| --- | --- |
| <kbd>enter</kbd> | `omp-session --resume <file>` |
| <kbd>ctrl-n</kbd> | `omp-session --new` (<kbd>down</kbd> and <kbd>ctrl-j</kbd> move down) |

## jobs

FILE holds the job table of the fish shell (`_jobs_bind` writes it). Entries: `%<id>  <state>  <command><TAB><id><TAB><pgid>`, newest first. The preview shows the cwd and start time of the job. Then it shows PID, STAT (`T` = stopped), time, CPU, RSS and arguments for each process in the group.

| Key | Action |
| --- | --- |
| <kbd>enter</kbd> | Print the job id; `_jobs_bind` runs `fg` |
| <kbd>ctrl-d</kbd> | SIGTERM, then SIGCONT, to the process group. When the group is gone (up to 1 s), the row goes away. |

**Needs:** `ps`, fish.

## agents

The script has a table of agents. A row shows only when `command -v <binary>` finds it. The description is part of the match, so `openai` finds `codex`. The preview shows the command, the path and its `readlink -f` target; it never runs the agent. <kbd>enter</kbd> `exec`s the agent in the cwd (`claude` with `--dangerously-skip-permissions`).

Agents, in table order: `omp`, `claude`, `codex`, `opencode`, `pi`, `gemini`, `agy`, `grok`, `ori`, `hermes`, `amp`, `droid`, `goose`, `aider`, `auggie`, `kiro-cli`, `cn`, `fractal`.

## obsidian

Vaults in `~/Documents/Obsidian` (depth 3), named by relative path, through `mtime-sort`. Preview: `eza --tree --level 2`.

| Key | Action |
| --- | --- |
| <kbd>enter</kbd> | `setsid -f xdg-open obsidian://open?path=<path>` |
| <kbd>ctrl-e</kbd> | `nvim .` in the vault |

`obsidian://open?path=` opens only vaults in `~/.config/obsidian/obsidian.json`. If the vault is not there and Obsidian is closed, `pick` adds it. If Obsidian runs, `pick` sends a notification and opens the vault switcher. **Needs:** `fd`, `jq`, `eza`, `obsidian`, `xdg-open`; `notify-send`.

## kitty-days

Day sessions from `~/.local/share/kitty-sessions/<monday>/<day>.kitty-session` (desktop layer). Entries: `<day>  <weekday>  week of <monday>  <n> tabs`. The preview shows each tab, each window's cwd and program, and the last 6 lines of its scrollback.

| Key | Action |
| --- | --- |
| <kbd>enter</kbd> | `setsid -f kitty --session <file>` |
| <kbd>ctrl-e</kbd> | The session file in `nvim` |

**Needs:** `kitty`, `python3`, GNU `date`.

## fzf widgets

fish, zsh and bash also load fzf's shell integration. These widgets use fzf defaults and `FZF_DEFAULT_OPTS`, not the options above.

| Key | Widget | Preview |
| --- | --- | --- |
| <kbd>ctrl-t</kbd> | Insert picked files at the cursor | `FZF_CTRL_T_OPTS`: `eza --tree --level 2` or `bat -n` |
| <kbd>alt-c</kbd> | cd into a picked directory | `FZF_ALT_C_OPTS`: `eza --tree --level 2` |
