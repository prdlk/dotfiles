# Other tools

Small configs, and packages without a config. Tools with their own page: [git](git.md), [GitHub CLI](github-cli.md), [lazygit](lazygit.md), [yazi](yazi.md), [topgrade](topgrade.md), [workmux](workmux.md), [pick](pick.md), [tmux](tmux.md), [fish](fish.md), [Starship](starship.md), [atuin](atuin.md), [SSH and GPG](ssh-and-gpg.md).

## bat

| Source | Target |
| --- | --- |
| `dot_config/bat/config`, `dot_config/bat/themes/{hazy-peak,cyberdream}.tmTheme` | `~/.config/bat/` |

```sh
--theme=auto
--theme-dark="hazy-peak"
--theme-light="ansi"
```

`auto` asks the terminal for its background (OSC 11). Piped output (fzf previews) cannot ask and gets the dark theme, so yazi previews pass `--theme=ansi`. [30-bat-cache](chezmoi-scripts.md#30-bat-cache) runs `bat cache --build` when any of these files changes. The yazi cyberdream flavor uses the cyberdream tmTheme.

## lazydocker

`dot_config/lazydocker/config.yml` → `~/.config/lazydocker/config.yml`.

```yaml
gui:
  border: rounded
  theme:
    activeBorderColor:
      - "#5ef1ff"
    inactiveBorderColor:
      - "#7b8496"
    selectedLineBgColor:
      - "#3c4048"
    optionsTextColor:
      - "#3c4048"
```

Other settings are lazydocker defaults. Alias `dd`; palette item **Lazydocker**.

## Neovim

The config is the external [prdlk/nvim](https://github.com/prdlk/nvim) at `~/.config/nvim` (AstroNvim). This repo only clones it ([Externals](externals.md)) and connects other tools to it:

| Where | What |
| --- | --- |
| `EDITOR`, `VISUAL` | `nvim` (gh uses it, because its `editor` is empty) |
| [Aliases](aliases.md) | `e`, `vim` (fish), `e.v`, `e.t` |
| [yazi](yazi.md) | `edit` opener and <kbd>Ctrl</kbd>+<kbd>v</kbd> / <kbd>Ctrl</kbd>+<kbd>x</kbd> through `yazi-nvim-open`, which needs `_G.EditFromYazi` (`lua/config/yazi_session.lua`) |
| [git](git.md#difftool) | `git difftool` runs `:CodeDiff` |
| [tmux](tmux.md) | `omp-continue` (`:OmpContinue`), smart-splits pane keys |

## LeetCode CLI

[night-slayer18/leetcode-cli](https://github.com/night-slayer18/leetcode-cli), command `leetcode`, alias `lc`. The repo does not install it. `~/.leetcode/` is local state, not managed.

| Item | Value |
| --- | --- |
| Credentials | System keychain item `leetcode-cli/auth` (Secret Service). `leetcode login` once per machine. |
| No Secret Service | `LEETCODECLI_CREDENTIAL_BACKEND=file` and `LEETCODECLI_MASTER_KEY=<secret>`: file `~/.leetcode/credentials.v2.enc.json` |
| Workspace | `~/.leetcode/workspaces/default/config.json`: `workDir` `~/Code/github.com/prdlk/leetcode/work/1` (absolute), `lang` `python3`, `site` `leetcode.com`, `editor` `nvim`, `syncRepo` `https://github.com/prdlk/leetcode.git` |

`leetcode login` needs both cookies, `LEETCODE_SESSION` and `csrftoken`. Without `csrftoken`, later commands fail with `Failed to access system keychain credentials.` or `Stored encrypted credentials could not be decrypted.`. To fix this, run `leetcode login` again with the `csrftoken` from DevTools → Application → Cookies → `leetcode.com`. On another user name or `$GHQ_ROOT`, run `leetcode config --workdir <path>`.

## Packages without a config

| Tool | Used by |
| --- | --- |
| `fzf` | Every [pick](pick.md) picker, fzf <kbd>ctrl-t</kbd> / <kbd>alt-c</kbd>, `gtm`, bunny `fuzzy_cmd` |
| `fd` | `pick`, `cp-appid` (desktop layer) |
| `ripgrep` | Neovim, `cp-appid` |
| `zoxide` | `zoxide init fish`, the `cd` functions, `ghg-clone`, `tmux-sessions` |
| `jq` | `pj`, the palette scripts, fish pnpm helpers, `skills-sync`, `gtm` |
| `gum` | `topgrade-run` (the `chezmoi update` / `update` confirm), `ai`, `ghn`, `gtm`, `ghg-clone`, `workmux-palette`, fish pnpm helpers |
| `btop` | Palette item **btop**; Waybar on Omarchy |
| `unzip` | Mason (Neovim) |
| `onefetch` | `gho`, `pick ghq-repos` |
| `fastfetch` | topgrade's post-command (system info after an upgrade) |
| `eza` | `ls` alias, previews |
| `python` / `python3` | `atuin-pick`, `omp-session`, `pj` |
| `tmux-expose`, `cargo-binstall` | `packages.mise` (`cargo:tmux-expose`), full install only: tmux `prefix E` |
| Victor Mono Nerd Font | Terminal font |
