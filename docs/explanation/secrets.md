# About secrets

The repo is public, but the machines need secrets: the API keys in `secrets.fish`, the ssh config and key pair, the atuin sync key, the omp credentials and the GPG secret keys. This page tells where each secret lives, how it gets to a machine, and how the master password fits in.

## Two stores

| Store | Holds | Encrypted with |
| --- | --- | --- |
| The password store (`~/.password-store`, a private repo) | API keys, ssh files, atuin key, omp credentials | The GPG key |
| This repo | The GPG secret keys and their revocation certificate | age, to one recipient |
| This repo | `key.txt.age`, the age identity | The master password |

So one chain unlocks everything: the master password gives the age identity, the identity gives the GPG key, and the GPG key decrypts the password store. The entries and the files they become are in [Password store](../reference/ssh-and-gpg.md#password-store).

## Why a password store

Before, every secret was an age-encrypted file in this repo. That had two problems. Anyone can copy the ciphertext of a public repo, so the master password was the only protection of every secret, also in every old commit. And each secret change was a commit to the dotfiles.

[pass](https://www.passwordstore.org) keeps each secret as one GPG-encrypted file in a separate private git repo. Its ciphertext is not public. A change is `pass edit` and `pass git push`, without a dotfiles commit. chezmoi renders the targets with its `pass` and `passRaw` template functions, so the plaintext is only in `$HOME`.

> **Warning:** A move out of the repo does not remove a secret from git history. The old ciphertext stays in every clone of the public repo. After you move a secret, rotate it.

## The master password

chezmoi encrypts the secret files that stay in the repo to one age public key, the **recipient**. The recipient is in `.chezmoi.toml.tmpl` and can be public. Only the private key, the **identity**, can decrypt the files.

The identity must get to every machine. A manual copy is easy to forget. So the repo contains the identity too, as `key.txt.age`, encrypted with a passphrase: the **master password**. `chezmoi init` asks for the password and writes the identity to `~/.config/chezmoi/key.txt`. Nothing moves between machines by hand.

The master password protects the GPG secret keys in a public repo. With the GPG key and access to the private store, it opens every secret. Use a long password.

A key from another setup is a special case. It exists, but it cannot decrypt the files, and the apply fails with `incorrect identity for recipient block`. So init compares the public key of the identity with the recipient. If they differ, init moves the key to `key.txt.stale` and asks for the password. The template `.chezmoitemplates/age-key` does the same check on every apply. `.chezmoiignore.tmpl` uses it to leave out every `encrypted_` file when the key is not usable.

## Why age, and why the built-in age

chezmoi supports age and gpg. age has small keys, no keyring and a passphrase mode. `age.useBuiltin = true` uses the age code inside chezmoi, so a new machine needs no `age` binary before the first apply.

## The GPG key

GPG keeps a secret key as one file per keygrip in `~/.gnupg/private-keys-v1.d`. Only those files are secret. The public key, user ID and signatures are in the keyring, which gpg builds itself. So the repo encrypts the `.key` files with age, and [40-gpg-import](../reference/chezmoi-scripts.md#40-gpg-import) imports the public key and sets ultimate trust. The `.key` files have no passphrase; age protects them in the repo.

A YubiKey can hold the key instead. Then the secret key never leaves the card, and each decryption needs the card and its PIN. The password store stays as it is, because it is encrypted to the same key. The move is a manual step that is not done yet: see [Move the GPG key to the YubiKey](../how-to/manage-secrets.md#move-the-gpg-key-to-the-yubikey).

gpg-agent keeps a passphrase for 12 hours at most. It keeps a card PIN with no time limit (gnupg's `CACHE_MODE_PIN`), and the card stays verified until it is reset. A cache TTL cannot change that. So fish clears the agent cache and stops scdaemon every 12 hours ([35-gpg-pin-expiry.fish](../reference/fish.md#35-gpg-pin-expiryfish)), and the next decryption asks for the PIN again.

## Which machines get secrets

A server does not need the ssh key or the API keys. So `chezmoi init` asks **Password store**, and the default is no. With no, chezmoi does not clone the store, does not ask about it, and never calls `pass`. Press Enter at the master password too, and the GPG key is not written either.

With yes, the store must also be reachable (prad.codes credentials) and decryptable. The template `.chezmoitemplates/pass-ready` checks this on every apply. Without it, `.chezmoiignore.tmpl` leaves out every file rendered from pass, so the apply does not fail on a `pass` call.

chezmoi reads the ignore rules before it writes any file. On a new machine, the first apply writes the GPG key and clones the store, but at its start pass could not decrypt yet. So the secrets come with the second apply.

## omp credentials

omp does not keep its credentials in a config file. It keeps API keys and OAuth logins (MCP OAuth logins too) in its database, `~/.omp/agent/agent.db`. A database is runtime state, so the repo does not link it. Instead, the password store holds the output of `omp auth export` as the entry `omp/credentials`.

The entry is not a target. [99-omp-auth](../reference/chezmoi-scripts.md#99-omp-auth) pipes `pass show omp/credentials` into `omp auth import -`, which merges the credentials into the database. The plaintext goes through a pipe and is never written to disk. The script runs again only when the entry changes. It is the last script of an apply, so the import never interrupts a running coding session in the middle of an apply. A change in omp goes the other way: after `/login` or `/logout`, [`omp-auth-save`](../reference/scripts.md#omp-auth-save) stores a new export and pushes the store.

One risk stays. Some OAuth providers rotate the refresh token: each refresh gives a new token and makes the old one invalid. When two machines share one login, each machine refreshes on its own. The newest refresh wins, and the other machine can lose the login. omp shows a warning about this when it exports. The fix is a new `/login` on that machine. API keys do not rotate, so they do not have this risk.

## Related

- [Master password](../reference/init.md#master-password) and [Password store](../reference/init.md#password-store): the init questions.
- [SSH and GPG](../reference/ssh-and-gpg.md): the files, the store entries, the YubiKey setup.
- [Manage secrets](../how-to/manage-secrets.md): add, edit or rotate secrets.
