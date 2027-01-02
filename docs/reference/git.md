# Git

The global git config.

| | |
| --- | --- |
| Source | `dot_gitconfig.tmpl` (template, so `~/.gitconfig` is a rendered copy) |
| Packages | `git`, `git-delta`. `git-split-diffs` is not in the manifest: install it yourself. |

## Identity

```ini
[user]
	email = {{ .email }}
	name = {{ .name }}
```

`.name` and `.email` come from `.chezmoidata/user.yaml`.

## Pagers

| Setting | Value | Used by |
| --- | --- | --- |
| `pager.diff` | `delta` | `git diff` |
| `core.pager` | `git-split-diffs --color \| less -+LFX` | Every other paged command |
| `[split-diffs] min-line-width` | `40` | |
| `[split-diffs] theme-name` | `dark` | |

`less -+LFX` resets `-L`, `-F` and `-X`, so less always uses the full screen.

### delta

delta reads `[delta]` for `git diff` and [lazygit](lazygit.md). `features = dark` selects `[delta "dark"]`. `--features=light` selects `[delta "light"]`. On Omarchy, lazygit passes `--features=<theme mode>`.

| `[delta]` option | Value |
| --- | --- |
| `features` | `dark` |
| `tabs` | `2` |
| `file-style` / `file-decoration-style` | `omit` / `none` |
| `line-numbers-left-format` / `-right-format` | `"{nm:>4} "` / `"│ {np:>4} "` |
| `line-numbers-left-style`, `-zero-style`, `-plus-style`, `-minus-style` | `white dim` |
| `wrap-left-symbol`, `wrap-right-symbol`, `wrap-right-prefix-symbol` | One space each |
| `hunk-label` | A Nerd Font glyph |

| Feature option | `dark` | `light` |
| --- | --- | --- |
| mode | `dark = true` | `light = true` |
| `syntax-theme` | delta default | `ansi` |
| `line-numbers-right-style` | `"#1f2335" dim` | `"#aeaeae"` |
| `plus-style` / `plus-emph-style` | `syntax "#0e250e"` / `syntax "#103610"` | `syntax "#bababa"` / `syntax "#a8a8a8"` |
| `minus-style` / `minus-emph-style` | `syntax "#402a26"` / `syntax "#45221c"` | `syntax "#d4bcbc"` / `syntax "#d9a9a9"` |
| `hunk-header-line-number-style` | `"#10233A"` | `"#474747"` |
| `hunk-header-style` / `-file-style` | `"#868E99"` / `"#868E99" dim` | `"#727272"` / `"#727272" dim` |
| `hunk-header-decoration-style` | `"#163050" ol ul` | `"#aeaeae" ol ul` |

## Difftool

```ini
[diff]
	tool = codediff
[difftool "codediff"]
	cmd = nvim \"$LOCAL\" \"$REMOTE\" +\"CodeDiff file $LOCAL $REMOTE\"
```

`:CodeDiff` comes from the nvim external. lazygit `openDiffTool` (<kbd>Ctrl</kbd>+<kbd>t</kbd>) uses it.

## Other settings

| Setting | Value | Effect |
| --- | --- | --- |
| `url "git@github.com:".pushInsteadOf` | `https://github.com/` | HTTPS clones push over SSH |
| `push.autoSetupRemote` | `true` | The first push sets the upstream |
| `advice.addIgnoredFile` | `false` | No hint for ignored paths |
| `beads.role` | `maintainer` | For the beads (`bd`) issue tracker |

## Credential helpers

Each host block sets an empty `helper =` first, then one helper. The file holds no credentials.

| Host | Helper |
| --- | --- |
| `https://github.com`, `https://gist.github.com` | `!gh auth git-credential` (token from `gh auth login`) |
| `https://prad.codes` | `!GITEA_CLI_CONFIG_DIR='<dir>' <path to gt> auth git-credential --host https://prad.codes`, `useHttpPath = true`. The template fills in `lookPath "gt"` and `gt config path`, as `gt auth setup-git` does. Without `gt`, it is `!gt …`. |
