# CloudServers52 (opt3): the Packer build VMs.

# Default allow out, v4 + v6 (build VMs fetch packages). v6 via the default gateway (HE), on purpose.
module "packer_allow_ipv4" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 0
  sequence_override = 301

  description = "Default allow LAN to any rule"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.packer
  }
}

moved {
  from = opnsense_firewall_filter.packer_allow_ipv4
  to   = module.packer_allow_ipv4.opnsense_firewall_filter.this
}

import {
  to = module.packer_allow_ipv4.opnsense_firewall_filter.this
  id = "b9ea39ac-4328-432b-88af-697521e53032"
}

module "packer_allow_ipv6" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 1
  sequence_override = 251

  description = "Default allow LAN IPv6 to any rule"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.packer
  }
}

moved {
  from = opnsense_firewall_filter.packer_allow_ipv6
  to   = module.packer_allow_ipv6.opnsense_firewall_filter.this
}

import {
  to = module.packer_allow_ipv6.opnsense_firewall_filter.this
  id = "7e346de9-ec10-4957-bf5d-85ecea82c45f"
}
