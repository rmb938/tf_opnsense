# One OPNsense filter rule (Firewall → Rules), placed by tier so the rule order in `filter.tf` (exceptions,
# then blocks, then default allows) holds by construction:
#
#   tier        sequence            action
#   exception    10,000 + 10*index  pass
#   block        50,000 + 10*index  reject  (`action = "block"` for a silent drop)
#   default     900,000 + 10*index  pass
#
# Every tier logs (`log = false` to opt out; filter.tf "Logging" says which rules do).
#
# `index` orders rules within a tier of the same group (one interface, or floating). The step of 10 leaves
# room to put a quick GUI rule between two of ours. OPNsense's maximum sequence is 999,999.
# Direction is always `in`.

locals {
  base = {
    exception = 10000
    block     = 50000
    default   = 900000
  }
}

resource "opnsense_firewall_filter" "this" {
  description = var.description
  sequence    = local.base[var.tier] + 10 * var.index
  categories  = var.categories
  enabled     = var.enabled

  interface = {
    interface = var.interfaces
  }

  filter = {
    action      = var.tier == "block" ? coalesce(var.action, "reject") : "pass"
    direction   = "in"
    ip_protocol = var.ip_protocol
    protocol    = var.protocol
    source      = var.src
    destination = var.dst
    log         = var.log
  }

  source_routing = var.gateway == null ? null : {
    gateway = var.gateway
  }
}
