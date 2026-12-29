#!/usr/bin/env bash
set -euo pipefail

# Install the private password store on a new machine.
# Clone URLs and the GPG identity live in an untracked local file.
LOCAL_CONFIG="${PASSWORD_MANAGER_CONFIG:-$HOME/.password-manager.local}"

if [ ! -f "$LOCAL_CONFIG" ]; then
  echo "Create $LOCAL_CONFIG with PASSWORD_STORE_REPO, PASSWORD_KEYS_REPO, and PASSWORD_GPG_IDENTITY." >&2
  exit 1
fi

# shellcheck source=/dev/null
. "$LOCAL_CONFIG"

: "${PASSWORD_STORE_REPO:?Set PASSWORD_STORE_REPO in $LOCAL_CONFIG}"
: "${PASSWORD_KEYS_REPO:?Set PASSWORD_KEYS_REPO in $LOCAL_CONFIG}"
: "${PASSWORD_GPG_IDENTITY:?Set PASSWORD_GPG_IDENTITY in $LOCAL_CONFIG}"

if [ -e "$HOME/.password-store" ]; then
  echo "~/.password-store already exists. Move it aside before rerunning." >&2
  exit 1
fi

git clone "$PASSWORD_STORE_REPO" "$HOME/.password-store"
git clone "$PASSWORD_KEYS_REPO" "$HOME/.password-keys"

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

gpg --import "$HOME/.password-keys/private.pgp"
gpg --import "$HOME/.password-keys/public.pgp"
rm -rf "$HOME/.password-keys"

# Allow changes on the new machine: trust, 5, save
gpg --edit-key "$PASSWORD_GPG_IDENTITY"
