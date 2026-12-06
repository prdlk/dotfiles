# bat

bat with the cyberdream tmTheme on dark terminals and the terminal's ANSI palette on light ones and automatic cache rebuilds on apply.

[bat](https://github.com/sharkdp/bat) is a `cat` replacement with syntax highlighting and git gutter marks. The repo picks cyberdream or `ansi` by terminal background and rebuilds bat's cache whenever those inputs change.

| | |
| --- | --- |
| Sources | `dot_config/bat/config`, `dot_config/bat/themes/cyberdream.tmTheme` |
| Targets | `~/.config/bat/config`, `~/.config/bat/themes/cyberdream.tmTheme` |
| Packages | `bat` (pacman) |

## config

bat's config file holds default command-line flags. Three are active:

**~/.config/bat/config**

```sh
--theme=auto
--theme-dark="cyberdream"
--theme-light="ansi"
```

`auto` asks the terminal for its background color (OSC 11; tmux answers with the pane's). A dark background gets cyberdream. A light one, such as Omarchy's Hazy Peak, gets `ansi`, which draws with the terminal's 16 colors and so renders in the theme's graphite palette. bat can only ask when its output is a terminal. Piped output (fzf previews) falls back to dark. [Yazi](yazi.md) previews pass `--theme=ansi` themselves for that reason.

The file also carries bat's stock commented examples (`--italic-text=always`, `--paging=never`, a mouse-enabled `--pager`, `--map-syntax`); none are enabled.

## Theme

`cyberdream.tmTheme` is a TextMate theme named "Cyberdream". Base settings:

| Key | Color |
| --- | --- |
| `background` | `#16181a` |
| `foreground`, `caret` | `#ffffff` |
| `lineHighlight`, `selection` | `#3c4048` |
| `findHighlight` | `#5ef1ff` |
| `activeGuide` | `#ffbd5e` |
| `bracketsForeground` | `#ff5ea0` (underlined) |
| Comments | `#7b8496` |

The same file is also used outside bat:

- The [yazi](yazi.md) cyberdream flavor points `syntect_theme` at `~/.config/bat/themes/cyberdream.tmTheme`.
- Yazi text previews run `bat -p --color=always --theme=ansi` through the piper plugin, so they use the terminal's palette rather than this theme.

## Cache rebuilds

bat only sees custom themes after `bat cache --build`. One script runs it:

| Script | When it runs |
| --- | --- |
| `.chezmoiscripts/run_onchange_after_30-bat-cache.sh.tmpl` | Embeds SHA-256 hashes of `cyberdream.tmTheme` and `config`, so it re-runs whenever either file changes. Exits quietly if `bat` is missing. |

## Other consumers

- The kitty tab bar shows a book icon while `bat` runs.
