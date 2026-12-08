# How to manage secrets

For the model, see [About secrets](../explanation/secrets.md). The store entries and the files they become are in [Password store](../reference/ssh-and-gpg.md#password-store).

## Use the password store on a machine

1. Make sure that git has HTTPS credentials for prad.codes (for example the `gt` login).
2. Run `chezmoi init --prompt`. Answer yes at **Password store**. (`--prompt` asks the other questions again too.) Type the master password if init asks for it.
3. Run `chezmoi apply`. It clones `~/.password-store` and writes the GPG key.
4. Run `chezmoi apply` again. It renders the secrets.

Without a terminal, give the answer as an argument: `chezmoi init --promptBool 'Password store=true'`.

## Unlock secrets on a machine that skipped the master password

1. Run `chezmoi init`.
2. Type the master password.
3. Run `chezmoi apply` twice. The first apply writes the GPG key; the second renders the secrets.

## Edit a secret

1. Run `pass edit <entry>`, for example `pass edit api/openrouter`.
2. Run `pass git push`.
3. Run `chezmoi apply`.

On the other machines, `chezmoi update` pulls the store and renders the change. `~/.atuin/data/key` is written only when it is missing, so a changed `atuin/key` does not replace it.

## Rotate a leaked API key

Do this when a key was in a log, a commit or any other plain or public place. Old encrypted copies stay in the public git history of this repo too.

1. Make a new key at the provider.
2. Revoke the old key there.
3. Put the new key in the store: do the steps in [Edit a secret](#edit-a-secret).

## Add a secret

1. Run `pass insert <entry>`. For a file with more than one line, use `pass insert --multiline <entry>`.
2. Run `pass git push`.
3. Use the entry in a template: `{{ pass "<entry>" }}` gives the first line, `{{ passRaw "<entry>" }}` the whole entry. For a fish variable, add a line to `dot_config/fish/conf.d/private_secrets.fish.tmpl`.
4. For a new target, add its path to the `pass-ready` list in `.chezmoiignore.tmpl`.
5. Commit the template.

Never add a secret to this repo, also not encrypted.

## Change the master password

Do this on a machine that has `~/.config/chezmoi/key.txt`.

1. Encrypt the key again with the new password:

   ```sh
   chezmoi age encrypt --passphrase --output "$(chezmoi source-path)/key.txt.age" ~/.config/chezmoi/key.txt
   ```

2. Commit `key.txt.age`.

Machines that have the key keep it. New machines need the new password.

## Change the GPG key

Do this after you add a subkey, change an expiry or a passphrase, or replace the key.

1. Add each new or changed secret key:

   ```sh
   chezmoi add --encrypt ~/.gnupg/private-keys-v1.d/<keygrip>.key
   ```

2. Remove the source file of each keygrip that is gone.
3. Export the public key:

   ```sh
   gpg --export --armor <fingerprint>
   ```

4. Paste the output into `key='…'` in `.chezmoiscripts/run_onchange_after_40-gpg-import.sh`.
5. If you replaced the key, encrypt the store to the new key: `pass init <fingerprint>`, then `pass git push`.
6. Commit. The changed script imports the key on the next apply.

## Move the GPG key to the YubiKey

This is not done yet. Do it once, on a machine that has the GPG secret key, with the YubiKey plugged in. `keytocard` moves a key; it does not copy it.

1. Back up the secret key to offline storage:

   ```sh
   gpg --armor --export-secret-keys AFBB6A3FA20C06F2B7A33EC92EBA475010000667 > gpg-secret-backup.asc
   ```

2. If the card still has the default PINs, change them: `ykman openpgp access change-pin`, then `ykman openpgp access change-admin-pin`.
3. Move the keys:

   ```sh
   gpg --edit-key AFBB6A3FA20C06F2B7A33EC92EBA475010000667
   ```

   1. `keytocard`, then select `1` (Signature key). This moves the primary key.
   2. `key 1`, then `keytocard`, then select `2` (Encryption key). This moves the encryption subkey.
   3. `save`. gpg replaces the local secret keys with stubs that point to the card.

4. Optional: require a touch for each decryption: `ykman openpgp keys set-touch dec on`. Use `sig` for signatures.
5. Check: `gpg --card-status` shows both keys, and `pass show api/openrouter >/dev/null` asks for the PIN and exits 0.
6. Remove the age-encrypted keys from the repo: `git rm private_dot_gnupg/private_private-keys-v1.d/encrypted_private_*.key.age`, then commit. The revocation certificate stays.
7. On every other machine, delete both `~/.gnupg/private-keys-v1.d/<keygrip>.key` files, plug in the card, and run `gpg --card-status`. gpg writes the stubs.

`pass` keeps working, because the store is encrypted to the same key. A new machine then needs the card: plug it in and run `gpg --card-status` before the second apply. For the PIN cache, see [Agent and smartcard](../reference/ssh-and-gpg.md#agent-and-smartcard).

## Sync omp credentials

omp keeps its API keys and OAuth logins in `~/.omp/agent/agent.db`. The password store holds them as `omp/credentials`. See [omp](../reference/omp.md#credentials).

### Save the credentials after a change

Do this after `/login` or `/logout` in omp, on a machine with the password store.

1. Run `omp-auth-save`. It stores the export and pushes the store.

Do not commit a plaintext `omp auth export`.

### Get the credentials on another machine

1. Run `chezmoi update`.

[99-omp-auth](../reference/chezmoi-scripts.md#99-omp-auth) sees the changed entry and imports it. A machine where pass cannot decrypt does not import it. See [Use the password store on a machine](#use-the-password-store-on-a-machine).

> **Warning:** Some providers replace the OAuth refresh token at each refresh. When two machines use the same login, the newest refresh wins, and the login on the other machine can stop. If this occurs, run `/login` again on that machine, then do the steps in [Save the credentials after a change](#save-the-credentials-after-a-change). API keys do not have this problem. For the reason, see [omp credentials](../explanation/secrets.md#omp-credentials).
