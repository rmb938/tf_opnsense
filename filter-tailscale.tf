# Tailscale (opt5)

# Disabled: kept as they were at import. Whether to delete them is a later PR.
module "tailscale_allow_ipv4" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 0
  sequence_override = 451

  enabled     = false
  description = "Default allow LAN to any rule"
  interfaces  = [local.interface.tailscale]
  categories  = [opnsense_firewall_category.tailscale.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.tailscale
  }
}

moved {
  from = opnsense_firewall_filter.tailscale_allow_ipv4
  to   = module.tailscale_allow_ipv4.opnsense_firewall_filter.this
}

import {
  to = module.tailscale_allow_ipv4.opnsense_firewall_filter.this
  id = "fdfd7fd2-8408-4141-b085-67a18d0fb1fe"
}

module "tailscale_allow_ipv6" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 1
  sequence_override = 501

  enabled     = false
  description = "Default allow LAN IPv6 to any rule"
  interfaces  = [local.interface.tailscale]
  categories  = [opnsense_firewall_category.tailscale.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.tailscale
  }
}

moved {
  from = opnsense_firewall_filter.tailscale_allow_ipv6
  to   = module.tailscale_allow_ipv6.opnsense_firewall_filter.this
}

import {
  to = module.tailscale_allow_ipv6.opnsense_firewall_filter.this
  id = "ab6ed502-bd87-48c7-b71a-815b452213ac"
}
