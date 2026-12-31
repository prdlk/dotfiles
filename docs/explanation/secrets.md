# About secrets

The repo is public, but it holds secrets: the ssh config and key pair, `secrets.fish` with API keys, the GPG secret keys, and the omp credentials. This page tells how age encryption keeps them safe and how the master password fits in.

## Two keys

chezmoi encrypts each secret file to one age public key, the **recipient**. The recipient is in `.chezmoi.toml.tmpl` and can be public. Only the private key, the **identity**, can decrypt the files.

The identity must get to every machine. A manual copy is easy to forget. So the repo contains the identity too, as `key.txt.age`, encrypted with a passphrase: the **master password**. `chezmoi init` asks for the password and writes the identity to `~/.config/chezmoi/key.txt`. Nothing moves between machines by hand.

The cost: the master password is the only protection of every secret in a public repo. Use a long password.

## Machines without the password

A server does not need the ssh key or the API keys. At `chezmoi init`, press Enter instead of the password. Then `.chezmoiignore.tmpl` ignores every `encrypted_` file. The apply does not try to decrypt them, so it does not fail. A later `chezmoi init` asks again.

A key from another setup is a special case. It exists, but it cannot decrypt the files, and the apply fails with `incorrect identity for recipient block`. So init checks that the identity belongs to the recipient: it encrypts a test string to the recipient and decrypts it with the identity (`.chezmoitemplates/age-key-check.sh`, through a throwaway chezmoi config, since chezmoi has no identity flag and 2.75 removed `age-keygen -y`). If that fails, init moves the key to `key.txt.stale` and asks for the password.

The template `.chezmoitemplates/age-key` does the same check on every apply. It returns `yes` only when `key.txt` is the identity of the recipient. `.chezmoiignore.tmpl` and [42-omp-auth](../reference/chezmoi-scripts.md#42-omp-auth) use it.

## Why age, and why the built-in age

chezmoi supports age and gpg. age has small keys, no keyring and a passphrase mode. `age.useBuiltin = true` uses the age code inside chezmoi, so a new machine needs no `age` binary before the first apply.

## The GPG key

GPG keeps a secret key as one file per keygrip in `~/.gnupg/private-keys-v1.d`. Only those files are secret. The public key, user ID and signatures are in the keyring, which gpg builds itself. So the repo encrypts the `.key` files with age, and [40-gpg-import](../reference/chezmoi-scripts.md#40-gpg-import) imports the public key and sets ultimate trust. The `.key` files have no passphrase; age protects them in the repo.

## omp credentials

omp does not keep its credentials in a config file. It keeps API keys and OAuth logins (MCP OAuth logins too) in its SQLite database, `~/.omp/agent/agent.db`. omp writes the database all the time, so the repo does not link it. Instead, the repo holds a snapshot: `omp-agent.db.gz.age`, the gzipped database age-encrypted to the same recipient as the other secrets. Some rows (the `user_secrets` table) omp seals with a master key from the OS keyring; the repo holds that key as `omp-credential-key.age`. Without it, another machine cannot open those rows.

Neither file is a target. [42-omp-auth](../reference/chezmoi-scripts.md#42-omp-auth) decrypts the snapshot and writes it over the live database with SQLite's backup API, so a running omp keeps its connection. The replaced database stays as `agent.db.pre-restore`. Then it gives the key to `omp auth key -`, which stores it in the keyring. The script runs again only when an encrypted file changes. A change in omp goes the other way: after `/login` or `/logout`, [`omp-auth-save`](../reference/scripts.md#omp-auth-save) writes a new snapshot, and you commit it.

The restore replaces the whole database, not only the credentials: usage history and caches come from the snapshot too. The machine that took a snapshot does not restore it: `omp-auth-save` writes the snapshot's hash to `agent.db.synced`, and the script skips a snapshot whose hash is there.

One risk stays. Some OAuth providers rotate the refresh token: each refresh gives a new token and makes the old one invalid. When two machines share one login, each machine refreshes on its own. The newest refresh wins, and the other machine can lose the login. A restore can do the same: it puts the snapshot's refresh token back over a newer one that the machine got after the snapshot. The fix is a new `/login` on that machine, then `omp-auth-save`. API keys do not rotate, so they do not have this risk.

## Related

- [Master password](../reference/init.md#master-password): exact messages and behavior.
- [Manage secrets](../how-to/manage-secrets.md): add, edit or rotate secrets.
