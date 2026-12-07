# GPG

The GPG key `Prad Nukala <prad@nuka.la>` (ed25519 signing, cv25519 encryption subkey), restored on every machine that gets the master password.

| | |
| --- | --- |
| Source | `private_dot_gnupg/private_private-keys-v1.d/encrypted_private_<keygrip>.key.age`, `private_dot_gnupg/private_openpgp-revocs.d/encrypted_private_<fingerprint>.rev.age`, `.chezmoiscripts/run_onchange_after_40-gpg-import.sh` |
| Target | `~/.gnupg/private-keys-v1.d/<keygrip>.key` and `~/.gnupg/openpgp-revocs.d/<fingerprint>.rev` (decrypted copies, mode 0600, in 0700 directories) |
| Packages | `gnupg` (Arch, Homebrew, apt) |

| | |
| --- | --- |
| Fingerprint | `AFBB6A3FA20C06F2B7A33EC92EBA475010000667` |
| Keygrips | `DC9050867E1D780385525FEA9F9996A2D82D1429` (primary, `[SC]`), `D037A10A313CF33FD304562D3BCF587D22043763` (subkey, `[E]`) |

## How it is restored

GnuPG keeps a secret key as one file per keygrip in `private-keys-v1.d`, read by gpg-agent, and the public key, user ID and signatures in the keyring (`public-keys.d/pubring.db` under keyboxd, `pubring.kbx` otherwise). Only the secret halves are secrets:

- The two `.key` files and the revocation certificate are age-encrypted (`chezmoi add --encrypt`) and written in the file phase, only with a working age key ([Master password](../chezmoi/config.md#master-password)); elsewhere `.chezmoiignore.tmpl` leaves them out.
- The public key is armored inside [`40-gpg-import`](../chezmoi/scripts.md#40-gpg-import), which imports it and sets its ownertrust to ultimate. It runs after the files, and again whenever the key in it changes.

The keyring itself, `trustdb.gpg`, `common.conf` and `random_seed` are not managed: gpg writes them, and each machine builds its own from the import. The `.key` files have no passphrase; the age encryption in the repo is their protection.

## Changing the key

After adding a subkey, changing expiry or a passphrase, or replacing the key:

```sh
chezmoi add --encrypt ~/.gnupg/private-keys-v1.d/<keygrip>.key   # each new or changed keygrip
gpg --export --armor <fingerprint>                                # paste into key='…' in 40-gpg-import
```

Remove the source file of a keygrip that is gone. A changed public key reruns the import on the next apply.
