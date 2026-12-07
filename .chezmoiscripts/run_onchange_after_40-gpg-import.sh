#!/bin/sh
# Import the GPG public key and trust it ultimately. The secret halves are the
# age-encrypted ~/.gnupg/private-keys-v1.d/<keygrip>.key files (written only
# with the master password); gpg-agent finds them by keygrip once the public
# key is in the keyring. Reruns when the key below changes.
set -eu
command -v gpg >/dev/null 2>&1 || exit 0
key='-----BEGIN PGP PUBLIC KEY BLOCK-----

mDMEaxNCCBYJKwYBBAHaRw8BAQdAmqo5Z50p++S0yFyK00Br3lI0pedyLjoR5rdK
F1IIwvS0GlByYWQgTnVrYWxhIDxwcmFkQG51a2EubGE+iJAEExYKADgWIQSvu2o/
ogwG8rejPskuukdQEAAGZwUCaxNCCAIbAwULCQgHAgYVCgkICwIEFgIDAQIeAQIX
gAAKCRAuukdQEAAGZznfAQDxRicrYwpnjuGJuFc9znj4YgJgCV809U0HAxAp3xqo
9gEA9sndc1kVxISxDg9qKHsDP6BelFmUpougxgUMdeCCuQK4OARrE0IIEgorBgEE
AZdVAQUBAQdAT2ROURGZ9N3VTXC1eIrZqWJ0AMCMgLcaKftQBynOYSYDAQgHiHgE
GBYKACAWIQSvu2o/ogwG8rejPskuukdQEAAGZwUCaxNCCAIbDAAKCRAuukdQEAAG
Z+KAAQDl/iznhy3CVx+l+jesaheGdMHTn5/SGyg6MxA48ZPlCgEA93GEgDwPqdc8
4rww0taKuJzug6DeuksrIPi64RMPggk=
=HInf
-----END PGP PUBLIC KEY BLOCK-----'
fpr=$(printf '%s\n' "$key" | gpg --show-keys --with-colons 2>/dev/null | awk -F: '$1 == "fpr" { print $10; exit }')
printf '%s\n' "$key" | gpg --batch --quiet --import
printf '%s:6:\n' "$fpr" | gpg --batch --quiet --import-ownertrust
