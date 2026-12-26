# InfraServers (opt2)

# Default allow out, v4 + v6. Servers use the default v6 gateway (the HE tunnel), on purpose.
resource "opnsense_firewall_filter" "infra_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 151
  categories  = [opnsense_firewall_category.infra.id]

  interface = {
    interface = [local.interface.infra]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.infra
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.infra_allow_ipv6
  id = "61b90612-ae59-41df-94f8-20a89ff95186"
}

resource "opnsense_firewall_filter" "infra_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 201
  categories  = [opnsense_firewall_category.infra.id]

  interface = {
    interface = [local.interface.infra]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.infra
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.infra_allow_ipv4
  id = "ff6365d5-a859-4348-bbc9-9841de39f470"
}
