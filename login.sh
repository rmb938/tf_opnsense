#!/usr/bin/env bash
# Reads the OPNsense API key + secret from 1Password and prints them as the provider's env vars. Usage,
# from this directory:
#
#   eval "$(./login.sh)"
#
# `op read` goes through the 1Password desktop app integration, so the app has to be unlocked.
# OPNSENSE_OP_ITEM overrides the item (`op://<vault>/<item>`); it needs the fields `key` and `secret`.
set -euo pipefail

# TODO(B43c): replace with the item's vault/item IDs once it exists, so a rename doesn't break it.
op_item="${OPNSENSE_OP_ITEM:-op://Private/tf_opnsense API key}"

if ! command -v op >/dev/null; then
  echo "login.sh: the 1Password CLI (op) isn't installed" >&2
  exit 1
fi
for field in key secret; do
  if ! value="$(op read -n "$op_item/$field")"; then
    echo "login.sh: couldn't read $op_item/$field from 1Password (app locked, CLI integration off, or wrong reference?)" >&2
    exit 1
  fi
  printf 'export OPNSENSE_API_%s=%q\n' "${field^^}" "$value"
done
unset value
echo "login.sh: OPNsense API key loaded" >&2
