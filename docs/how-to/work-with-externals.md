# How to work with externals

An external is a git checkout in `$HOME` with its own repo. The list is in [Externals](../reference/externals.md).

## Edit an external

1. Go to the checkout: `cd ~/.config/<app>`.
2. Edit, commit and push there.

There is nothing to commit in this repo. Do not run `chezmoi add` on these paths.

## Get remote changes

| Scope | Command |
| --- | --- |
| Every external (and the rest of the update) | `chezmoi update` |
| Every external only | `chezmoi apply --refresh-externals` |
| One external | `chezmoi apply --refresh-externals ~/.config/<app>`, or `git pull` in the checkout |

A checkout with local commits does not fast-forward. Commit and push (or stash) first.

## Move a config out to an external

1. Make the new repo. Copy the files from `dot_config/<app>` and remove the chezmoi prefixes. A `symlink_x` file becomes a real symlink.
2. Commit and push the new repo.
3. Add `.chezmoiexternals/<app>.toml`. Copy the format of an entry in `.chezmoiexternal.toml` and do not add `refreshPeriod`.
4. For a private repo, add the target to `privateExternals` in `.chezmoidata/externals.yaml`.
5. Run `git rm -r dot_config/<app>`.
6. Remove the `<app>` lines from `.chezmoiignore.tmpl` and `.gitignore`.
7. Move the old directory aside and apply:

   ```sh
   mv ~/.config/<app> /tmp/bak && chezmoi apply --force ~/.config/<app>
   ```

8. Compare `/tmp/bak` with the new checkout. Then delete the backup.
9. Update the docs: the tool page in `docs/reference/`, [Externals](../reference/externals.md), and [Source layout](../reference/source-layout.md).
10. Update aliases that use the old source path (`.chezmoidata/aliases.yaml`, and the fish-only list in `20-aliases.fish.tmpl`).

## Move an external back in

1. Copy the tracked files into `dot_config/<app>`. Add `executable_` prefixes where necessary.
2. Run `git rm` on the `.toml` file.
3. Move the `.git` directory of the checkout aside.
4. Run `chezmoi apply --force ~/.config/<app>`.
5. Remove the target from `privateExternals` in `.chezmoidata/externals.yaml`, if it is there.
6. On each other machine, run `chezmoi update`. [06-overrides](../reference/chezmoi-scripts.md#06-overrides) replaces the regular files of the old checkout with links. Then move the `.git` directory of the old checkout aside.

### Move off the old omp checkout

`~/.omp` was a private external. It is now local in this repo (see [omp](../reference/omp.md)). Do these steps on a machine that still has the old checkout.

1. Run `chezmoi update`.
2. Read the output of 06-overrides. A file that was equal to the repo file is now a link. A file that was different is now a link too, and the old content stays as `<file>.bak-<time>`.
3. Compare each `.bak-<time>` file with the link. Copy the changes that you want into the repo, then delete the backup.
4. Move the old git data aside. The checkout does not sync any more:

   ```sh
   mkdir -p /tmp/omp-old && mv ~/.omp/.git ~/.omp/.gitignore /tmp/omp-old/
   ```

`~/.omp/loops` and the runtime state (sessions, caches) stay on the disk. chezmoi does not manage them. `agent.db` is restored from an encrypted snapshot: see [omp credentials](../reference/omp.md#credentials).

## Verify

Run `git -C ~/.config/<app> status -sb`. The checkout must be clean and follow `origin/main`.
