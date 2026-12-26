# OPNsense firewall rules, aliases and NAT, applied from the desktop only (see README). CI never plans or
# applies this: it reaches the LAN through OPNsense, so a bad apply from CI could cut its own path, and the
# API key is full control of the firewall rules. The state bucket (tf_gcp_rmb-lab `tf_opnsense.tf`) has no
# CI IAM bindings.
terraform {
  required_version = "~> 1.17.0"

  required_providers {
    # Pre-1.0: breaking changes can come in any minor release, so pin exactly and read every plan.
    opnsense = {
      source  = "browningluke/opnsense"
      version = "0.28.0"
    }
  }

  backend "gcs" {
    bucket = "rmb-lab-tf_opnsense"
  }
}

# The API key and secret come from 1Password via `login.sh` (OPNSENSE_API_KEY, OPNSENSE_API_SECRET). The GUI
# cert is from step-ca and the desktop trusts it, so TLS is verified (allow_insecure stays false).
provider "opnsense" {
  uri = "https://pfsense.rmb938.me"
}
