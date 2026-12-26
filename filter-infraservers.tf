# InfraServers (opt2)

# Default allow out, v4 + v6. Servers use the default v6 gateway (the HE tunnel), on purpose.
module "infra_allow_ipv4" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 0
  sequence_override = 201

  description = "Default allow LAN to any rule"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.infra
  }
}

moved {
  from = opnsense_firewall_filter.infra_allow_ipv4
  to   = module.infra_allow_ipv4.opnsense_firewall_filter.this
}

import {
  to = module.infra_allow_ipv4.opnsense_firewall_filter.this
  id = "ff6365d5-a859-4348-bbc9-9841de39f470"
}

module "infra_allow_ipv6" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 1
  sequence_override = 151

  description = "Default allow LAN IPv6 to any rule"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.infra
  }
}

moved {
  from = opnsense_firewall_filter.infra_allow_ipv6
  to   = module.infra_allow_ipv6.opnsense_firewall_filter.this
}

import {
  to = module.infra_allow_ipv6.opnsense_firewall_filter.this
  id = "61b90612-ae59-41df-94f8-20a89ff95186"
}
