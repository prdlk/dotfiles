# How to manage secrets

For the model, see [About secrets](../explanation/secrets.md).

## Unlock secrets on a machine that skipped them

1. Run `chezmoi init`.
2. Type the master password.
3. Run `chezmoi apply`.

## Add an encrypted file

1. Run `chezmoi add --encrypt <target>`. The source gets an `encrypted_` file.
2. Commit the source file.

Machines with the key decrypt it on the next apply. Machines without the key ignore it.

## Edit an encrypted file

1. Run `chezmoi edit <target>`, for example `chezmoi edit ~/.config/fish/conf.d/secrets.fish`.
2. Run `chezmoi apply <target>`.
3. Commit the source file.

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
5. Commit. The changed script imports the key on the next apply.

## Sync omp credentials

omp keeps its API keys and OAuth logins in `~/.omp/agent/agent.db`. The repo holds a snapshot of that database as `omp-agent.db.gz.age`, and omp's credential key as `omp-credential-key.age`. See [omp](../reference/omp.md#credentials).

### Save the credentials after a change

Do this after `/login` or `/logout` in omp, on a machine with the age key.

1. Run `omp-auth-save`.
2. Commit `omp-agent.db.gz.age` and `omp-credential-key.age`.
3. Push the commit.

Do not commit a plaintext `agent.db` or `omp auth export`.

### Get the credentials on another machine

1. Run `chezmoi update`.

[42-omp-auth](../reference/chezmoi-scripts.md#42-omp-auth) sees the changed file and imports it. A machine without the age key does not import it. To unlock it, see [Unlock secrets on a machine that skipped them](#unlock-secrets-on-a-machine-that-skipped-them).

> **Warning:** Some providers replace the OAuth refresh token at each refresh. When two machines use the same login, the newest refresh wins, and the login on the other machine can stop. If this occurs, run `/login` again on that machine, then do the steps in [Save the credentials after a change](#save-the-credentials-after-a-change). API keys do not have this problem. For the reason, see [omp credentials](../explanation/secrets.md#omp-credentials).
