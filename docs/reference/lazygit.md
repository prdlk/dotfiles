# lazygit

The lazygit config.

| | |
| --- | --- |
| Source | `dot_config/lazygit/config.yml`, `dot_config/lazygit/ii-theme.yml` |
| Target | `~/.config/lazygit/` (symlinks) |
| Started by | `gg`, <kbd>ctrl-g</kbd> (fish, zsh), tmux `prefix g`, the palette **Lazygit** item, nvim `<C-g><C-g>` |

## Theme

`config.yml` has the cyberdream theme from cyberdream.nvim (`extras/lazygit/cyberdream.yml`):

| Key | Color |
| --- | --- |
| `activeBorderColor` | `#5ef1ff` |
| `inactiveBorderColor` | `#7b8496` |
| `searchingActiveBorderColor` | `#ff5ef1` |
| `optionsTextColor`, `selectedLineBgColor`, `cherryPickedCommitBgColor` | `#3c4048` |
| `cherryPickedCommitFgColor` | `#ff5ea0` |
| `unstagedChangesColor` | `#ffbd5e` |
| `defaultFgColor`, `authorColors."*"` | `#ffffff` |

On Omarchy, the session sets `LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.local/state/omarchy/current/theme/lazygit.yml"`. The second file comes from the active theme (`~/.config/omarchy/themed/lazygit.yml.tpl`) and wins. It also sets `diffRenderers` to `delta --features=<mode> --paging=never`.

`ii-theme.yml` (from the ii wallpaper theme system) is not loaded. To use it: `LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,$HOME/.config/lazygit/ii-theme.yml" lazygit`.

## GUI and git

| Option | Value |
| --- | --- |
| `border` | `rounded` |
| `sidePanelWidth`, `expandFocusedSidePanel` / `expandedSidePanelWeight` | `0.4`, `true` / `2` |
| `mainPanelSplitMode`, `enlargedSideViewLocation` | `horizontal`, `left` |
| `showBottomLine`, `showRandomTip`, `showPanelJumps` | `false` |
| `showCommandLog` / `commandLogSize` | `true` / `4` |
| `showIcons`, `nerdFontsVersion`, `showFileIcons`, `showFileTree` | `true`, `"3"`, `true`, `true` |
| `commitAuthorShortLength` / `LongLength`, `commitHashLength` | `2` / `17`, `8` |
| `timeFormat` / `shortTimeFormat` | `02 Jan 06` / `3:04PM` |
| `filterMode` | `fuzzy` |
| `statusPanelView` | `allBranchesLog` |
| `skipDiscardChangeWarning`, `skipStashWarning` | `true` |
| `diffRenderers` | `delta --dark --paging=never` (`colorArg: always`) |
| `commit.autoWrapCommitMessage` / `autoWrapWidth` | `true` / `72` |
| `mainBranches` | `develop` |
| `skipHookPrefix` | `WIP` |
| `autoFetch`, `autoRefresh`, `fetchAll` | `true` |
| `log.order` / `showGraph` / `showWholeGraph` | `topo-order` / `always` / `true` |
| `refresher.refreshInterval` / `fetchInterval` | `10` s / `60` s |
| `update.method` / `days` | `background` / `14` |
| `quitOnTopLevelReturn`, `disableStartupPopups` | `true` |
| `notARepository` | `skip` |
| `os.openLink` | `~/.local/share/omarchy/bin/omarchy-launch-webapp {{link}}` (Omarchy only) |
| `os.copyToClipboardCmd` / `readFromClipboardCmd` | `wl-copy` / `wl-paste` (Wayland only) |
| `worktree.defaultPath` | `~/Work` |

The file also writes out the full keybinding map. Most values are lazygit defaults. Read `config.yml` for the full map.

## Custom commands

| Key | Context | Command | Output |
| --- | --- | --- | --- |
| <kbd>Ctrl</kbd>+<kbd>i</kbd> | global | `gitv {{.Repository.Owner}}/{{.Repository.Name}}` | terminal |
| <kbd>Ctrl</kbd>+<kbd>w</kbd> | global | `gwm` | terminal |
| <kbd>Ctrl</kbd>+<kbd>a</kbd> | global | `wrkflw` | terminal |
| <kbd>Ctrl</kbd>+<kbd>p</kbd> | global | `github prs` | terminal |
| <kbd>F</kbd> | files | `gh repo sync && gh clean-branches --force` | log |
| <kbd>c</kbd> | files | `gh commit --auto` (no prompts) | log |
| <kbd>A</kbd>, <kbd>C</kbd> | files | `gh commit` | terminal |
| <kbd>a</kbd> | files | `git add` the file if it has unstaged changes, else `git reset` it | |
| <kbd>R</kbd> | files | [`tagger`](scripts.md#tagger): select the next semver tag, add a message, `tagger push` | log |
| <kbd>Ctrl</kbd>+<kbd>d</kbd> | files | `gh dash` | terminal |
| <kbd>Ctrl</kbd>+<kbd>o</kbd> | files | `gop` | |
| <kbd>o</kbd> | localBranches | `gh pr create --fill -w` | |
| <kbd>C</kbd> | localBranches | `gh repo sync && gh clean-branches --force` | log |
| <kbd>O</kbd> | commits | `hub browse -- "commit/{{.SelectedLocalCommit.Hash}}"` | |

The repo does not install `gitv`, `gwm`, `wrkflw`, `github` or `hub`.

> **Warning:** Some custom keys replace built-in keys:
>
> - files: <kbd>c</kbd>, <kbd>C</kbd>, <kbd>a</kbd>. The built-in commit stays on <kbd>w</kbd>, which skips hooks.
> - universal: <kbd>Ctrl</kbd>+<kbd>w</kbd>, <kbd>Ctrl</kbd>+<kbd>p</kbd>, <kbd>Ctrl</kbd>+<kbd>d</kbd>, <kbd>Ctrl</kbd>+<kbd>o</kbd>.
> - commits: <kbd>O</kbd>.
>
> Most terminals send <kbd>Tab</kbd> for <kbd>Ctrl</kbd>+<kbd>i</kbd>.
