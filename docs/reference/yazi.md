# yazi

The yazi file manager config.

| | |
| --- | --- |
| Source | `dot_config/yazi/`: `yazi.toml`, `keymap.toml`, `init.lua`, `package.toml`, `theme.toml`, `vfs.toml`, `flavors/{cyberdream,cherry-blossom,ii-auto}.yazi/`, `plugins/bunny.yazi/` (vendored) |
| Target | `~/.config/yazi/` (symlinks; the directory is real) |
| Packages | `yazi`, `unzip`, previewers `ffmpeg`, `7zip`, `poppler`, `resvg`, `imagemagick` (not Ubuntu), opener `mpv`. Not installed: `ffmpegthumbnailer`, `leaf`. |
| Plugins | [35-yazi-plugins](chezmoi-scripts.md#35-yazi-plugins) runs `ya pkg install` |

## yazi.toml

| Setting | Value |
| --- | --- |
| `mgr.ratio` | `[0, 2, 6]`: no parent column; list 2/8, preview 6/8 |
| `opener.play` | `mpv %s`, `orphan = true` |
| `opener.edit` | `yazi-nvim-open %s`, `block = true` |
| `opener.open` | `xdg-open %s1` |
| `open.prepend_rules` | `*.{md,markdown}`: `fry`, `edit`, `open` (no `fry` opener is defined) |
| Previewers | `text/*` and `application/{mbox,javascript,wine-extension-ini}`: `piper -- bat -p --color=always --theme=ansi --terminal-width=$w "$1"` |

## Keymap

All entries are `[[mgr.prepend_keymap]]`, so the default keymap stays.

| Keys | Action |
| --- | --- |
| <kbd>l</kbd> | `plugin smart-enter` |
| <kbd>F</kbd> | `plugin smart-filter` |
| <kbd>g</kbd> <kbd>r</kbd> | cd to the git root |
| <kbd>g</kbd> <kbd>C</kbd> / <kbd>d</kbd> / <kbd>D</kbd> / <kbd>l</kbd> / <kbd>p</kbd> | cd to `~/.local/share/chezmoi` / `~/Downloads` / `$GHQ_ROOT/github.com` / `~/.local` / `~/Pictures` |
| <kbd>g</kbd> <kbd>o</kbd> <kbd>p</kbd> / <kbd>r</kbd> / <kbd>w</kbd> | cd to `~/Documents/Obsidian/Personal` / `Research` / `Walletbase` |
| <kbd>g</kbd> <kbd>b</kbd> / <kbd>f</kbd> | Back / forward |
| <kbd>g</kbd> <kbd>m</kbd> <kbd>p</kbd> / <kbd>s</kbd> / <kbd>h</kbd> | `sftp://gdrive-personal` / `gdrive-sonr` / `gdrive-hyperauth` (the `vfs.toml` services are in comments, so these do not work) |
| <kbd>g</kbd> <kbd>m</kbd> <kbd>m</kbd> | cd to `/run/media/$USER`, where udisks2 mounts removable drives (automounted by `udiskie` or Omarchy's `omarchy-drive-automount`; Linux only, and Ubuntu mounts in `/media/$USER` instead) |
| <kbd>;</kbd> / <kbd>'</kbd> | bunny hop menu / fuzzy search of hops |
| <kbd>Ctrl</kbd>+<kbd>e</kbd> | `$SHELL -c nvim` in the current directory: nvim starts with no file argument |
| <kbd>Ctrl</kbd>+<kbd>o</kbd> | `omp` in the current directory |
| <kbd>Ctrl</kbd>+<kbd>g</kbd> | [`pick ghq-repos`](pick.md#ghq-repos), then `ya emit cd` |
| <kbd>Ctrl</kbd>+<kbd>v</kbd> / <kbd>Ctrl</kbd>+<kbd>x</kbd> | `yazi-nvim-open vsplit` / `split` (in an nvim terminal only) |
| <kbd>A</kbd> | `create --dir` |
| <kbd>N</kbd> | `bulk_create` |
| <kbd>Shift</kbd>+<kbd>Tab</kbd> | `$SHELL` in the current directory; `q` there also quits yazi |
| <kbd>Ctrl</kbd>+<kbd>q</kbd> | Quit |

## Plugins

`package.toml` pins each plugin to a commit and hash. `[flavor] deps` is empty.

| Plugin | Rev | Use |
| --- | --- | --- |
| `yazi-rs/plugins:smart-filter` | `efa4d79` | <kbd>F</kbd> |
| `yazi-rs/plugins:smart-enter` | `efa4d79` | <kbd>l</kbd> |
| `yazi-rs/plugins:piper` | `efa4d79` | bat previewers |
| `yazi-rs/plugins:git` | `efa4d79` | `require("git"):setup { order = 1500 }` |
| `yazi-rs/plugins:no-status` | `efa4d79` | `require("no-status"):setup()` |
| `uhs-robert/sshfs` | `a8b8903` | `require("sshfs"):setup()` |
| `stelcodes/bunny` | `71b14a3`, vendored | <kbd>;</kbd>, <kbd>'</kbd> |
| `Rolv-Apneseth/starship`, `mikavilpas/easyjump.yazi:easyjump`, `coder0x6675/osc7`, `WhoSowSee/mdv-previewer`, `yazi-rs/plugins:vcs-files` | various | Installed, not used |

bunny is vendored in `plugins/bunny.yazi/` because its repo has a git symlink to a directory that `ya pkg` cannot make. To update it, copy the files from upstream again.

bunny setup: `desc_strategy = "path"`, `ephemeral = true`, `tabs = true`, `notify = false`, `fuzzy_cmd = "fzf"`.

| Hop | Path |
| --- | --- |
| <kbd>/</kbd>, <kbd>t</kbd>, <kbd>~</kbd> | `/`, `/tmp`, `~` |
| <kbd>m</kbd>, <kbd>d</kbd>, <kbd>D</kbd>, <kbd>c</kbd> | `~/Music`, `~/Desktop`, `~/Developer`, `~/.config` |
| <kbd>l</kbd> <kbd>s</kbd> / <kbd>b</kbd> / <kbd>t</kbd> | `~/.local/share` / `bin` / `state` |

## Theme

`theme.toml` selects no flavor, so yazi uses its built-in ANSI theme. Its `[icon]` table (directory, file and extension rules with Catppuccin Mocha colors) outranks every flavor. Flavors in `flavors/`, not selected: `cyberdream.yazi` (`syntect_theme` = the bat cyberdream tmTheme), `cherry-blossom.yazi`, `ii-auto.yazi` (generated). To select one, add `[flavor]` with `dark = "cyberdream"` to `theme.toml`.

## Shell entry points

| Entry | Behavior |
| --- | --- |
| `y`, `yy` (functions) | yazi with `--cwd-file`, then cd to its last directory |
| <kbd>ctrl-f</kbd> | `yy` (fish, zsh) |
| Aliases | `e.y`, `e.k`, `e.f`, `e.v`, `e.h`, `cdc`, `cdl`, `cdw`, `,,` ([Aliases](aliases.md)) |

The Neovim bridge is [`yazi-nvim-open`](scripts.md#yazi-nvim-open). It needs `_G.EditFromYazi` from the nvim config.
