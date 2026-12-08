# Externals

The git repos that chezmoi clones into `$HOME`. The source tree holds only their `.toml` declarations. For the model, see [Externals model](../explanation/externals-model.md). For tasks, see [Work with externals](../how-to/work-with-externals.md).

| Target | Repo | Declared in | Note |
| --- | --- | --- | --- |
| `~/.config/nvim` | [prdlk/nvim](https://github.com/prdlk/nvim) | `.chezmoiexternal.toml` | Neovim config (AstroNvim) |
| `~/.config/tmux/plugins/tpm` | [tmux-plugins/tpm](https://github.com/tmux-plugins/tpm) | `.chezmoiexternal.toml` | tmux plugin manager |
| `~/.config/tmux/plugins/tmux-palette-plugin` | [prdlk/tmux-palette-plugin](https://github.com/prdlk/tmux-palette-plugin) | `.chezmoiexternal.toml` | Fork with the palette `query` item |
| `~/.password-store` | [prad.codes/env/password-store](https://prad.codes/env/password-store) (private) | `.chezmoiexternals/password-store.toml` | The password store. Only on some machines: see [The password store](#the-password-store). |

tmux (`dot_config/tmux`), tmux-palette (`dot_config/tmux-palette`), fish (`dot_config/fish`) and omp (`dot_omp`, see [omp](omp.md)) are local files in this repo, not externals. kitty, Ghostty, `~/.config/omarchy` and the other Omarchy externals belong to the desktop layer. The repo has no git submodules.

## Format

Every entry is a `git-repo` external with the same pull arguments and no `refreshPeriod`. The nvim entry in `.chezmoiexternal.toml`:

```toml
[".config/nvim"]
    type = "git-repo"
    url = "https://github.com/prdlk/nvim.git"
    [".config/nvim".pull]
        args = ["--ff-only", "--no-rebase"]
```

`.chezmoiexternal.toml` holds several entries. A file `.chezmoiexternals/<name>.toml` holds one entry. chezmoi reads both. `.chezmoiexternals/` holds only `password-store.toml`.

| Setting | Effect |
| --- | --- |
| `type = "git-repo"` | `git clone` when the target is missing |
| No `refreshPeriod` | `chezmoi apply` never pulls |
| `--ff-only` | A diverged checkout fails the pull instead of a merge commit |
| `--no-rebase` | Overrides the user's `pull.rebase=true`, which refuses a checkout with uncommitted changes |

## Behavior per command

| Command | Effect on externals |
| --- | --- |
| `chezmoi apply` | Clones a missing external. Never pulls. |
| `chezmoi update` | [05-externals](chezmoi-scripts.md#05-externals) runs `git pull --ff-only --no-rebase` in every checkout and prints `<target>: <old>..<new>` for each that moved |
| `chezmoi apply --refresh-externals` (`-R`) | Pulls through chezmoi, without the rest of an update |

A checkout that cannot fast-forward stays as it is, with `warning: <target>: git pull … failed; left as it was`.

## Private externals

`.chezmoidata/externals.yaml` has the list `privateExternals`. At the moment, the list is empty. Without GitHub HTTPS credentials (`.chezmoitemplates/github-access`), `.chezmoiignore.tmpl` ignores each listed target, `05-externals` skips it, and init does not ask about it.

## The password store

`~/.password-store` is not in `privateExternals`; it has its own condition. Without `data.secrets` ([Password store](init.md#password-store)) or without git HTTPS credentials for prad.codes (`.chezmoitemplates/prad-codes-access`), `.chezmoiignore.tmpl` ignores it and `05-externals` skips it. Without `data.secrets`, init does not ask about it. `pass` commits in the checkout; push with `pass git push`. For the entries, see [Password store](ssh-and-gpg.md#password-store).

## Existing targets

A target that exists and is not a checkout stops the apply. `chezmoi init` asks whether to replace it. See [Existing configs](init.md#existing-configs).
