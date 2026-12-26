#!/usr/bin/env bash
# Loads the API key (login.sh, from 1Password) and runs `terraform apply`, which shows the plan and asks
# for "yes" before changing anything. Extra args go to terraform. Before saying yes, note the newest entry
# in System → Configuration → History (see README "Rollback").
set -euo pipefail
cd "$(dirname "$0")"

eval "$(./login.sh)"
terraform init -lockfile=readonly -input=false >/dev/null
terraform apply "$@"
