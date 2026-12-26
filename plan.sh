#!/usr/bin/env bash
# Loads the API key (login.sh, from 1Password) and runs `terraform plan`. Extra args go to terraform.
set -euo pipefail
cd "$(dirname "$0")"

eval "$(./login.sh)"
terraform init -lockfile=readonly -input=false >/dev/null
terraform plan "$@"
