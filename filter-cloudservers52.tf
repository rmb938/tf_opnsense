# CloudServers52 (opt3): the Packer build VMs.

# Default allow out, v4 + v6 (build VMs fetch packages). v6 via the default gateway (HE), on purpose.
resource "opnsense_firewall_filter" "packer_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 251
  categories  = [opnsense_firewall_category.packer.id]

  interface = {
    interface = [local.interface.packer]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.packer
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.packer_allow_ipv6
  id = "7e346de9-ec10-4957-bf5d-85ecea82c45f"
}

resource "opnsense_firewall_filter" "packer_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 301
  categories  = [opnsense_firewall_category.packer.id]

  interface = {
    interface = [local.interface.packer]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.packer
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.packer_allow_ipv4
  id = "b9ea39ac-4328-432b-88af-697521e53032"
}
