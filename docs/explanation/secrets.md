# About secrets

The repo is public, but it holds secrets: the ssh config and key pair, `secrets.fish` with API keys, the GPG secret keys, and the omp credentials. This page tells how age encryption keeps them safe and how the master password fits in.

## Two keys

chezmoi encrypts each secret file to one age public key, the **recipient**. The recipient is in `.chezmoi.toml.tmpl` and can be public. Only the private key, the **identity**, can decrypt the files.

The identity must get to every machine. A manual copy is easy to forget. So the repo contains the identity too, as `key.txt.age`, encrypted with a passphrase: the **master password**. `chezmoi init` asks for the password and writes the identity to `~/.config/chezmoi/key.txt`. Nothing moves between machines by hand.

The cost: the master password is the only protection of every secret in a public repo. Use a long password.

## Machines without the password

A server does not need the ssh key or the API keys. At `chezmoi init`, press Enter instead of the password. Then `.chezmoiignore.tmpl` ignores every `encrypted_` file. The apply does not try to decrypt them, so it does not fail. A later `chezmoi init` asks again.

A key from another setup is a special case. It exists, but it cannot decrypt the files, and the apply fails with `incorrect identity for recipient block`. So init compares the public key of the identity with the recipient. If they differ, init moves the key to `key.txt.stale` and asks for the password.

The template `.chezmoitemplates/age-key` does the same check on every apply. It returns `yes` only when `key.txt` is the identity of the recipient. `.chezmoiignore.tmpl` and [42-omp-auth](../reference/chezmoi-scripts.md#42-omp-auth) use it.

## Why age, and why the built-in age

chezmoi supports age and gpg. age has small keys, no keyring and a passphrase mode. `age.useBuiltin = true` uses the age code inside chezmoi, so a new machine needs no `age` binary before the first apply.

## The GPG key

GPG keeps a secret key as one file per keygrip in `~/.gnupg/private-keys-v1.d`. Only those files are secret. The public key, user ID and signatures are in the keyring, which gpg builds itself. So the repo encrypts the `.key` files with age, and [40-gpg-import](../reference/chezmoi-scripts.md#40-gpg-import) imports the public key and sets ultimate trust. The `.key` files have no passphrase; age protects them in the repo.

## omp credentials

omp does not keep its credentials in a config file. It keeps API keys and OAuth logins (MCP OAuth logins too) in its database, `~/.omp/agent/agent.db`. A database is runtime state, so the repo does not link it. Instead, the repo holds `omp-credentials.json.age`: the output of `omp auth export`, age-encrypted to the same recipient as the other secrets.

The file is not a target. [42-omp-auth](../reference/chezmoi-scripts.md#42-omp-auth) decrypts it into `omp auth import -`, which merges the credentials into the database. The plaintext goes through a pipe and is never written to disk. The script runs again only when the encrypted file changes. A change in omp goes the other way: after `/login` or `/logout`, [`omp-auth-save`](../reference/scripts.md#omp-auth-save) writes a new encrypted file, and you commit it.

One risk stays. Some OAuth providers rotate the refresh token: each refresh gives a new token and makes the old one invalid. When two machines share one login, each machine refreshes on its own. The newest refresh wins, and the other machine can lose the login. omp shows a warning about this when it exports. The fix is a new `/login` on that machine. API keys do not rotate, so they do not have this risk.

## Related

- [Master password](../reference/init.md#master-password): exact messages and behavior.
- [Manage secrets](../how-to/manage-secrets.md): add, edit or rotate secrets.
