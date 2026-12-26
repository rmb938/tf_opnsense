# Tailscale (opt5)

# Disabled: kept as they were at import. Whether to delete them is a later PR.
resource "opnsense_firewall_filter" "tailscale_allow_ipv4" {
  enabled     = false
  description = "Default allow LAN to any rule"
  sequence    = 451
  categories  = [opnsense_firewall_category.tailscale.id]

  interface = {
    interface = [local.interface.tailscale]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.tailscale
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.tailscale_allow_ipv4
  id = "fdfd7fd2-8408-4141-b085-67a18d0fb1fe"
}

resource "opnsense_firewall_filter" "tailscale_allow_ipv6" {
  enabled     = false
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 501
  categories  = [opnsense_firewall_category.tailscale.id]

  interface = {
    interface = [local.interface.tailscale]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.tailscale
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.tailscale_allow_ipv6
  id = "ab6ed502-bd87-48c7-b71a-815b452213ac"
}
