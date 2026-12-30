---
slug: index
---

# dotfiles documentation

prdlk's developer environment for Arch, macOS and Ubuntu, managed with [chezmoi](https://chezmoi.io): shells, editors, tmux and TUI tools. On [Omarchy](https://omarchy.org), a separate desktop layer ([os/envfiles](https://prad.codes/os/envfiles)) adds the desktop.

```sh
sh -c "$(curl -fsSL https://dots.prd.lk/install.sh)"
```

The documentation has four parts. Select the part for your need.

## Tutorials: learn by doing

- [Set up a new machine](tutorials/set-up-a-machine.md): from nothing to a working environment.
- [Make a first change](tutorials/make-a-first-change.md): edit a symlinked file and a template.

## How-to guides: do a task

- [Install in other ways](how-to/install-variants.md): no terminal, servers, SSH clone, dry run, container test, the Omarchy desktop layer.
- [Update a machine](how-to/update-machines.md): `update`, `chezmoi update`, apply only, `dotsync`.
- [Change a config](how-to/change-a-config.md): plain files, templates, private files, new files, scripts, removal.
- [Add a package](how-to/add-a-package.md)
- [Add an alias](how-to/add-an-alias.md)
- [Manage secrets](how-to/manage-secrets.md): encrypted files, the master password, the GPG key, omp credentials.
- [Work with externals](how-to/work-with-externals.md): edit, pull, move a config out or back in, move off the old omp checkout.
- [Add or remove an agent skill](how-to/add-an-agent-skill.md)
- [Customize tmux](how-to/customize-tmux.md): palette items, key bindings, tab icons.
- [Fix common problems](how-to/troubleshoot.md)

## Reference: look up facts

| Setup | Shell | Tools |
| --- | --- | --- |
| [install.sh and chezmoi init](reference/init.md) | [fish](reference/fish.md) | [tmux](reference/tmux.md) |
| [Platforms](reference/platforms.md) | [bash and zsh](reference/bash-zsh.md) | [pick](reference/pick.md) |
| [Source layout](reference/source-layout.md) | [Aliases](reference/aliases.md) | [git](reference/git.md) |
| [Data files](reference/data.md) | [Shell key bindings](reference/keybindings.md) | [GitHub CLI](reference/github-cli.md) |
| [chezmoi scripts](reference/chezmoi-scripts.md) | [Scripts](reference/scripts.md) | [lazygit](reference/lazygit.md) |
| [Externals](reference/externals.md) | [Starship](reference/starship.md) | [yazi](reference/yazi.md) |
| [Theme](reference/theme.md) | [atuin](reference/atuin.md) | [topgrade](reference/topgrade.md) |
| | | [Ghostty](reference/ghostty.md) |
| | | [OmniWM](reference/omniwm.md) |
| | | [Tern](reference/tern.md) |
| | | [workmux](reference/workmux.md) |
| | | [omp](reference/omp.md) |
| | | [SSH and GPG](reference/ssh-and-gpg.md) |
| | | [Other tools](reference/tools.md): bat, lazydocker, Neovim, LeetCode |

## Explanation: understand the design

- [About the layers](explanation/layers.md): dotfiles, Umbriel and the Omarchy desktop.
- [About init, apply and update](explanation/updates.md)
- [About symlink mode](explanation/symlink-mode.md)
- [About externals](explanation/externals-model.md)
- [About secrets](explanation/secrets.md)
- [About packages and platforms](explanation/packages-and-platforms.md)
- [About the shells](explanation/shells.md)
- [About the pickers](explanation/pickers.md)
- [About the tmux design](explanation/tmux.md)
- [About agent skills](explanation/agent-skills.md)

The desktop layer has [its own documentation](https://prad.codes/os/envfiles/src/branch/main/docs/README.md).
