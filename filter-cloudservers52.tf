# CloudServers52 (opt3): the Packer build VMs.

# B22 (inter-VLAN default deny): a build VM reaches only the internet (packages) and the firewall's DNS
# and NTP (floating rules) and DHCP (automatic rules). Packer itself runs on magic-pie and SSHes in from
# Devices; the build VM gets its cloud-init from a Proxmox drive, so it never connects back. Anything a build
# turns out to need on the LAN shows as a logged reject in Live View (filter on igb7): add an exception above
# these for it.

# step-ca's HTTPS API on the Pi. The `hardened` build (the bootstrap role's `step ca root`, pinned by
# fingerprint) downloads the homelab root from it; later families inherit the file. An exception, so it
# sits above the rfc1918 block.
module "packer_to_step_ca" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 0

  description = "CloudServers52 to step-ca (HTTPS)"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = local.interface.packer
  }
  dst = {
    net  = "192.168.23.51"
    port = "https"
  }
}

# The firewall's GUI/SSH. Its own rule: `(self)` includes the firewall's WAN addresses, which rfc1918 doesn't cover.
module "packer_block_to_fw_admin" {
  source = "./modules/rule"
  tier   = "block"
  index  = 0

  description = "Block CloudServers52 to the firewall GUI/SSH"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet46"
  protocol    = "TCP"
  src = {
    net = local.interface.packer
  }
  dst = {
    net  = "(self)"
    port = opnsense_firewall_alias.fw_admin_ports.name
  }
}

# Every private address: the other VLANs (step-ca and the rest of InfraServers included), the firewall's
# own addresses, and any private network added later.
module "packer_block_to_rfc1918" {
  source = "./modules/rule"
  tier   = "block"
  index  = 1

  description = "Block CloudServers52 to private networks"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.packer
  }
  dst = {
    net = opnsense_firewall_alias.rfc1918.name
  }
}

# The v6 counterpart: LocalIPv6 is our HE /48 (every VLAN's v6 prefix and the firewall's own addresses), ULA,
# link-local and multicast. ND, RA and DHCPv6 still pass on the automatic rules, DNS and NTP to the firewall
# on the floating rules, both before this.
module "packer_block_to_local_ipv6" {
  source = "./modules/rule"
  tier   = "block"
  index  = 2

  description = "Block CloudServers52 to local IPv6 networks"
  interfaces  = [local.interface.packer]
  categories  = [opnsense_firewall_category.packer.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.packer
  }
  dst = {
    net = opnsense_firewall_alias.local_ipv6.name
  }
}

# Default allow out, v4 + v6 (build VMs fetch packages). v6 via the default gateway (HE), on purpose.
module "packer_allow_ipv4" {
  source = "./modules/rule"
  tier   = "default"
  index  = 0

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
  source = "./modules/rule"
  tier   = "default"
  index  = 1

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
