# How to change a config

First, find the owner of the file:

- A path in `chezmoi managed` belongs to this repo.
- A path in an [external](../reference/externals.md) (`~/.config/nvim`, `~/.omp`, the tmux plugin forks) belongs to its own repo. See [Work with externals](work-with-externals.md).
- Desktop files (Hyprland, Waybar, Ghostty, kitty) belong to the desktop layer. Use `chezmoi-desktop`.

## Edit a plain file

Plain files are symlinks into the repo.

1. Edit the file in place, for example `~/.config/tmux/tmux.conf`.
2. Commit the change in `~/.local/share/chezmoi`.

## Edit a template

A `.tmpl` target is a rendered copy. An edit to the copy is lost.

1. Run `chezmoi edit <target>`, or open the `.tmpl` file in the repo.
2. Run `chezmoi apply <target>`.
3. Commit the change.

To see the rendered result first, run `chezmoi cat <target>` or `chezmoi execute-template < <file>.tmpl`.

## Edit a private or executable file

`private_` and `executable_` targets are copies.

1. Edit the target in place.
2. Run `chezmoi re-add <target>` to copy the change into the repo.
3. Commit the change.

## Add a new config file

1. Run `chezmoi add <target>`. Add `--template` for a file with template data. For a secret, see [Manage secrets](manage-secrets.md).
2. Run `chezmoi apply`. The target becomes a symlink.
3. If the config calls a new binary, [add the package](add-a-package.md).
4. Make sure that the config works on Arch, macOS and Ubuntu. If it cannot, gate it on `.chezmoi.os` in `.chezmoiignore.tmpl`.
5. Commit the change.

## Add a script to ~/.local/bin

1. Make the file `dot_local/bin/executable_<name>`.
2. Use `sh` or `bash`, so every shell can run it.
3. Run `chezmoi apply`.
4. Add a section to [Scripts](../reference/scripts.md).

## Remove a config file

1. Run `git rm` on the source file.
2. Run `chezmoi apply`. [50-stale-links](../reference/chezmoi-scripts.md#50-stale-links) removes the dead symlink.
3. If the old target was a real file (a template, an `executable_` script) or a clone, add it to `.chezmoiremove`.

## Verify a change

1. Run `chezmoi diff`. After an apply, the output must be empty.
2. Run `chezmoi managed | grep <app>` to see the target.
3. For a big change, test on Ubuntu. See [Test on Ubuntu in a container](install-variants.md#test-on-ubuntu-in-a-container).
4. Update the matching page in `docs/` when the behavior changes.
