#!/usr/bin/env bash
set -euo pipefail

# Install the private password store on a new machine.
if [ -e "$HOME/.password-store" ]; then
  echo "~/.password-store already exists. Move it aside before rerunning." >&2
  exit 1
fi

git clone git@github.com:lferreira/pwd-store.git "$HOME/.password-store"
git clone git@github.com:lferreira/pwd-keys.git "$HOME/pwd-keys"

# Remember to edit the private key: gpg --edit-key <private-key>
# According to this post, OpenKeychain doesn't support AEAD encryption
# (default in gpg 2.3). Dropping the OCB option from the key's preference
# string also fixed the issue:
#
# gpg --edit-key <key-id>
# gpg> showpref
# gpg> setpref AES256 AES192 AES 3DES SHA512 SHA384 SHA256 SHA224 SHA1 ZLIB BZIP2 ZIP
# gpg> save
# pass init <key-id>

gpg --import "$HOME/pwd-keys/private.pgp"
gpg --import "$HOME/pwd-keys/public.pgp"
rm -rf "$HOME/pwd-keys"

# Allow changes on the new machine: trust, 5, save
gpg --edit-key luizhgferreira@gmail.com
