#!/usr/bin/env bash
# Reads the OPNsense API key + secret from 1Password and prints them as the provider's env vars. Usage,
# from this directory:
#
#   eval "$(./login.sh)"
#
# `op read` goes through the 1Password desktop app integration, so the app has to be unlocked.
# OPNSENSE_OP_ITEM overrides the item (`op://<vault>/<item>`): an API Credential item whose `username`
# ("key name" in the app) holds the key and whose `credential` holds the secret.
set -euo pipefail

# Vault "Private", item "pfsense.rmb938.me - terraform api key", by ID so a rename doesn't break it.
op_item="${OPNSENSE_OP_ITEM:-op://ovnq2ecfghrxqb5ls6pu6ufyjy/pkxu4c6lf32b7jio6utrnp75z4}"

if ! command -v op >/dev/null; then
  echo "login.sh: the 1Password CLI (op) isn't installed" >&2
  exit 1
fi
read_field() {
  if ! op read -n "$op_item/$1"; then
    echo "login.sh: couldn't read $op_item/$1 from 1Password (app locked, CLI integration off, or wrong reference?)" >&2
    exit 1
  fi
}
key="$(read_field username)"
secret="$(read_field credential)"
printf 'export OPNSENSE_API_KEY=%q\n' "$key"
printf 'export OPNSENSE_API_SECRET=%q\n' "$secret"
unset key secret
echo "login.sh: OPNsense API key loaded" >&2
