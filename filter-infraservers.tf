# InfraServers (opt2)

# B22 (inter-VLAN default deny): servers and VMs never open connections into the other VLANs or to the
# firewall's GUI/SSH. Replies to connections opened from Devices (magic-pie, HAProxy, Plex, SMB) still pass,
# since the firewall keeps state for those. DNS and NTP to the firewall pass on the floating rules, DHCP on
# the automatic rules, and the internet on the default allow below. Every block is v4 + v6 (`inet46`; see
# filter-devices.tf for how OPNsense expands it).

# Prometheus scrapes the firewall's node exporter (B79). An exception, above every block: the exporter listens
# on 192.168.20.254 (MANAGEMENT), which infra_block_to_mgmt catches, and 9100 is in fw_admin_ports.
module "infra_prometheus_to_fw_node_exporter" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 0

  description = "Prometheus to the firewall node exporter"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = "192.168.23.58"
  }
  dst = {
    net  = "192.168.20.254"
    port = "9100"
  }
}

# The firewall's GUI/SSH (and node exporter). Its own rule: `(self)` includes the firewall's WAN addresses, which no net block covers.
module "infra_block_to_fw_admin" {
  source = "./modules/rule"
  tier   = "block"
  index  = 0

  description = "Block InfraServers to the firewall GUI/SSH"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet46"
  protocol    = "TCP"
  src = {
    net = local.interface.infra
  }
  dst = {
    net  = "(self)"
    port = opnsense_firewall_alias.fw_admin_ports.name
  }
}

module "infra_block_to_devices" {
  source = "./modules/rule"
  tier   = "block"
  index  = 1

  description = "Block InfraServers to Devices"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet46"
  protocol    = "any"
  src = {
    net = local.interface.infra
  }
  dst = {
    net = local.interface.devices
  }
}

module "infra_block_to_mgmt" {
  source = "./modules/rule"
  tier   = "block"
  index  = 2

  description = "Block InfraServers to MANAGEMENT"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet46"
  protocol    = "any"
  src = {
    net = local.interface.infra
  }
  dst = {
    net = local.interface.mgmt
  }
}

module "infra_block_to_packer" {
  source = "./modules/rule"
  tier   = "block"
  index  = 3

  description = "Block InfraServers to CloudServers52"
  interfaces  = [local.interface.infra]
  categories  = [opnsense_firewall_category.infra.id]
  ip_protocol = "inet46"
  protocol    = "any"
  src = {
    net = local.interface.infra
  }
  dst = {
    net = local.interface.packer
  }
}

# Default allow out, v4 + v6. Servers use the default v6 gateway (the HE tunnel), on purpose.
module "infra_allow_ipv4" {
  source = "./modules/rule"
  tier   = "default"
  index  = 0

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
  source = "./modules/rule"
  tier   = "default"
  index  = 1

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
