# Config and OS family

The .chezmoi.toml.tmpl config template, its master password prompt, the os-family template, symlink mode, age encryption, and where the resulting data is used.

`.chezmoi.toml.tmpl` is rendered by `chezmoi init` into `~/.config/chezmoi/chezmoi.toml`. It decrypts the age key with the master password and turns on symlink mode and age encryption. There are no machine roles; per-OS behavior comes from the [os-family template](#os-family). The git name and email are fixed in `.chezmoidata/user.yaml`, not asked.

## Prompts

`chezmoi init` asks everything up front, so `chezmoi apply` never stops to ask: the master password, **Install** (`full` or `slim`), whether to replace each existing config in the way of an external, and on a first init the sudo password. There is no per-package picker.

### Install

Asked once per machine (`promptChoiceOnce`), stored as `data.install`, kept on later inits (`chezmoi init --prompt` asks again).

| Choice | Installs |
| --- | --- |
| `full` | Everything in [`packages.yaml`](data.md#packagesyaml) |
| `slim` | All but the `packages.shared.cargo` crates (`cargo-binstall`, `cargo-update`, `mandible`, `ytunnel`, `tmux-expose`, `livediff`: rustup plus those installs, palette items and helpers only). What the servers run |

Without a terminal, pass it: `chezmoi init --apply --promptChoice 'Install=slim' https://github.com/prdlk/dotfiles.git`. Independently of the choice, a machine without GitHub HTTPS credentials leaves out the private externals (`.chezmoidata/externals.yaml`: omp), and one without the master password leaves out the encrypted files.

### Existing configs

For every `git-repo` external whose target exists and is not a checkout (a non-empty directory or a file; a hand-made `~/.config/nvim`, for example), init asks `Replace <target> with <url> (old copy kept as <target>.bak-<time>)`, default yes. Asked once per path while it is in the way, stored in `[data.replace]` (`"<path>" = true|false`). Private externals are not asked about without GitHub HTTPS credentials.

- `true`: [05-externals](scripts.md#05-externals) moves the old copy aside and clones the repo on the next apply.
- `false`: the path is listed in `.chezmoiignore.tmpl` and that external is skipped.

A target that gets in the way after init stops the apply with a message to run `chezmoi init` again.

### sudo

On a machine's first init only (no `install` recorded yet), init runs `sudo -v` so the package install does not ask mid-apply. Skipped as root, without sudo, when sudo needs no password, and without a terminal.

### Master password

Asked at `chezmoi init`, before anything else, whenever the source has `key.txt.age` and `~/.config/chezmoi/key.txt` is not a working key: missing, or a key whose public key (`chezmoi age-keygen -y`) is not the configured `age.recipient`. A key left from another setup would otherwise make `chezmoi apply` fail with `incorrect identity for recipient block`; init moves it to `key.txt.stale` and asks. The template reads the password from the terminal (`/dev/tty`, not echoed) and pipes it to `chezmoi --no-tty age decrypt --passphrase --output ~/.config/chezmoi/key.txt key.txt.age`, then makes the key mode 600. Every try reports its result on the terminal: a wrong password prints a red `✗ Wrong password; try again (N left).` and asks again (three tries in all, two retries; the third miss prints `✗ Wrong password.`), a right one prints a green `✓ Password accepted; secrets unlocked.`, and any other decrypt error (a damaged `key.txt.age`) is printed and skips the secrets. The decrypt error is told apart by chezmoi's `incorrect passphrase` message. If the password is right but the decrypted key is not the recipient's (`key.txt.age` out of date), it is moved to `key.txt.stale` too.

Enter alone skips the secrets; so do three wrong tries and running without a terminal (a script, a container without `-it`). Without a working key, `.chezmoiignore.tmpl` lists every `encrypted_` source file's target, so `chezmoi apply` leaves them out instead of failing to decrypt them, and warns that the key does not match when one is there. A later `chezmoi init` asks for the password again.

Encrypted today: `~/.ssh/config`, `~/.ssh/id_ed25519` and `id_ed25519.pub`, and `~/.config/fish/conf.d/secrets.fish`. free-router's `~/.config/free-router/env` is encrypted in the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/free-router.md) with the same key. Edit one with `chezmoi edit <target>`; add one with `chezmoi add --encrypt <target>`.

`key.txt.age` is the age identity encrypted with the password (age's scrypt passphrase mode) and committed; `.chezmoiignore.tmpl` keeps it out of `$HOME`. The repo is public, so the password is the only protection of every secret in it: use a long one. To change it, re-encrypt the key on a machine that has it and commit the result:

```sh
chezmoi age encrypt --passphrase --output "$(chezmoi source-path)/key.txt.age" ~/.config/chezmoi/key.txt
```

## Source

**.chezmoi.toml.tmpl** (after the password prompt above)

```toml
mode = "symlink"
encryption = "age"

[age]
    identity = "~/.config/chezmoi/key.txt"
    recipient = "age1v6j26xeydxgn5vtv2unjszd5aq6a0l6s50plc6x539u95usmhyeqxcup96"
    useBuiltin = true
```

## os-family

`.chezmoitemplates/os-family` renders to one word that scripts and templates use to pick a package manifest. Call it with `{{ template "os-family" . }}` (or `includeTemplate "os-family" .` to store the result).

| Output | Machines |
| --- | --- |
| `arch` | Linux whose `osRelease.id` or `idLike` contains `arch`: Arch and derivatives such as Omarchy |
| `debian` | Linux whose `id` or `idLike` contains `debian` or `ubuntu`: Ubuntu, Debian and derivatives |
| `darwin` | macOS |
| empty | Anything else; the package script prints a warning and installs nothing |

What differs by family is covered in [Apply scripts](scripts.md) and [Data files](data.md#per-os-install-keys). The Omarchy desktop layer is not part of this repo: it is installed separately ([Omarchy desktop layer](../installation.md#omarchy-desktop-layer)).

## Mode

`mode = "symlink"` makes `chezmoi apply` link plain files in `$HOME` back to the source tree. Templates, `private_`, `executable_`, and encrypted files are still written as real files. The [overview](README.md#symlink-mode) covers the editing consequences.

## Age encryption

| Setting | Value | Effect |
| --- | --- | --- |
| `encryption` | `"age"` | `chezmoi add --encrypt` and `encrypted_` source files use age. |
| `age.identity` | `~/.config/chezmoi/key.txt` | Private key used to decrypt, written by the [master password](#master-password) prompt from `key.txt.age`. Never committed in plain text. |
| `age.recipient` | `age1v6j26xeydxgn5vtv2unjszd5aq6a0l6s50plc6x539u95usmhyeqxcup96` | Public key files are encrypted to. Safe to publish. |
| `age.useBuiltin` | `true` | Uses chezmoi's built-in age implementation; the `age` binary is not required. |

Add a secret with `chezmoi add --encrypt <file>`: the source gets an `encrypted_` file, every machine that has the key decrypts it on apply, and machines that skipped the password leave it out ([Master password](#master-password)).

## Template data

`.chezmoidata/*.yaml` is merged into the template data (`.name` and `.email` from `user.yaml`, `.packages`, `.aliases`, `.skills`; see [Data files](data.md)), next to built-ins such as `.chezmoi.os` and `.chezmoi.osRelease`. The config's own `[data]` holds `install` and the `replace` table ([Prompts](#prompts)).

| Variable | Consumed by | Use |
| --- | --- | --- |
| `.name` | `dot_gitconfig.tmpl` | `[user] name` in `~/.gitconfig` |
| `.email` | `dot_gitconfig.tmpl` | `[user] email` in `~/.gitconfig` |
| `os-family` | `run_onchange_before_10-packages.sh.tmpl` | Chooses pacman + AUR, Homebrew or apt |
| `os-family` | `run_onchange_after_15-tools.sh.tmpl` | Installs mise on Ubuntu and adds the `mise` specs of `packages.tools`; sources Homebrew's environment on macOS |
| `.chezmoi.osRelease` | `.chezmoitemplates/os-family` | `id` and `idLike` pick the family |

**dot_gitconfig.tmpl**

```ini
[user]
	email = {{ .email }}
	name = {{ .name }}
```

The rest of `~/.gitconfig` is covered under [Tools](../tools/README.md).
