# Devices (lan)

# B22 (inter-VLAN default deny): what Devices may reach in the other VLANs and on the firewall itself.
# The exceptions first, then logged blocks that make them the only way from Devices into InfraServers,
# MANAGEMENT, CloudServers52 and the firewall's GUI/SSH. Everything else (the internet, DHCP and DNS to the
# firewall) still reaches the default allow or the automatic/floating rules. v4 only: Devices have no stable
# v6 addresses, so v6 host allows wait until they do, and the v6 blocks come in a later PR.

# The admin desktop reaches everything: every VLAN (SSH to VMs, TrueNAS UI, IPMI on MANAGEMENT, Packer
# build VMs on CloudServers52 over SSH) and the firewall's GUI/SSH. First, so no later Devices rule can lock
# it out.
module "devices_magic_pie_to_any" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 0
  sequence_override = 301

  description = "magic-pie (admin desktop) to anything"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = opnsense_firewall_alias.magic_pie.name
  }
}

moved {
  from = opnsense_firewall_filter.devices_magic_pie_to_any
  to   = module.devices_magic_pie_to_any.opnsense_firewall_filter.this
}

# The firewall's GUI/SSH from the living room desktop: with magic-pie the way in when the internet, and so
# Tailscale, is down. Not from every Devices host, since the GUI has no 2FA yet.
# An exception, above every block, not just the GUI/SSH one: `(self)` includes the firewall's addresses in
# the other VLANs (the GUI is used at 192.168.20.254 on MANAGEMENT), which the net blocks would catch first.
module "devices_living_room_desktop_to_fw_admin" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 1
  sequence_override = 302

  description = "LivingRoomDesktop to the firewall GUI/SSH"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = opnsense_firewall_alias.living_room_desktop.name
  }
  dst = {
    net  = "(self)"
    port = opnsense_firewall_alias.fw_admin_ports.name
  }
}

moved {
  from = opnsense_firewall_filter.devices_living_room_desktop_to_fw_admin
  to   = module.devices_living_room_desktop_to_fw_admin.opnsense_firewall_filter.this
}

# Apps via the HAProxy t1 VIP on InfraServers.
module "devices_to_haproxy_t1" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 2
  sequence_override = 303

  description = "Devices to the HAProxy t1 VIP (HTTP/HTTPS)"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = local.interface.devices
  }
  dst = {
    net  = "192.168.23.46"
    port = opnsense_firewall_alias.web_ports.name
  }
}

moved {
  from = opnsense_firewall_filter.devices_to_haproxy_t1
  to   = module.devices_to_haproxy_t1.opnsense_firewall_filter.this
}

# Plex on TrueNAS.
module "devices_to_plex" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 3
  sequence_override = 304

  description = "Devices to Plex on TrueNAS"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = local.interface.devices
  }
  dst = {
    net  = "192.168.23.40"
    port = "32400"
  }
}

moved {
  from = opnsense_firewall_filter.devices_to_plex
  to   = module.devices_to_plex.opnsense_firewall_filter.this
}

# SMB to TrueNAS, only from the living room desktop (Windows uploads).
module "devices_living_room_desktop_to_truenas_smb" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 4
  sequence_override = 305

  description = "LivingRoomDesktop to TrueNAS SMB"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = opnsense_firewall_alias.living_room_desktop.name
  }
  dst = {
    net  = "192.168.23.40"
    port = "445"
  }
}

moved {
  from = opnsense_firewall_filter.devices_living_room_desktop_to_truenas_smb
  to   = module.devices_living_room_desktop_to_truenas_smb.opnsense_firewall_filter.this
}

# Copies of the automatic anti-lockout rule, as on MANAGEMENT. Disabled by B22 (magic-pie and
# LivingRoomDesktop have their own exceptions now, and the GUI/SSH block would shadow these anyway); delete
# after a few quiet days.
module "devices_anti_lockout_https" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 5
  sequence_override = 313

  enabled     = false
  description = "Anti-Lockout Rule"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  dst = {
    net  = "(self)"
    port = "https"
  }
}

moved {
  from = opnsense_firewall_filter.devices_anti_lockout_https
  to   = module.devices_anti_lockout_https.opnsense_firewall_filter.this
}

import {
  to = module.devices_anti_lockout_https.opnsense_firewall_filter.this
  id = "a6617733-6a7c-430c-9709-65272dd5f8fb"
}

module "devices_anti_lockout_http" {
  source            = "./modules/rule"
  tier              = "exception"
  index             = 6
  sequence_override = 326

  enabled     = false
  description = "Anti-Lockout Rule"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  dst = {
    net  = "(self)"
    port = "http"
  }
}

moved {
  from = opnsense_firewall_filter.devices_anti_lockout_http
  to   = module.devices_anti_lockout_http.opnsense_firewall_filter.this
}

import {
  to = module.devices_anti_lockout_http.opnsense_firewall_filter.this
  id = "9b8b06b0-ccd4-4540-99cf-3891d084caf1"
}

# Nothing else from Devices reaches the other VLANs: not the rest of InfraServers (OpenBao, Consul,
# TrueNAS UI), MANAGEMENT (IPMI) or the Packer build VMs. Logged, so a missing exception shows in Live View.
module "devices_block_to_infra" {
  source            = "./modules/rule"
  tier              = "block"
  index             = 0
  sequence_override = 306

  description = "Block Devices to InfraServers"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
  dst = {
    net = local.interface.infra
  }
}

moved {
  from = opnsense_firewall_filter.devices_block_to_infra
  to   = module.devices_block_to_infra.opnsense_firewall_filter.this
}

module "devices_block_to_mgmt" {
  source            = "./modules/rule"
  tier              = "block"
  index             = 1
  sequence_override = 307

  description = "Block Devices to MANAGEMENT"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
  dst = {
    net = local.interface.mgmt
  }
}

moved {
  from = opnsense_firewall_filter.devices_block_to_mgmt
  to   = module.devices_block_to_mgmt.opnsense_firewall_filter.this
}

module "devices_block_to_packer" {
  source            = "./modules/rule"
  tier              = "block"
  index             = 2
  sequence_override = 308

  description = "Block Devices to CloudServers52"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
  dst = {
    net = local.interface.packer
  }
}

moved {
  from = opnsense_firewall_filter.devices_block_to_packer
  to   = module.devices_block_to_packer.opnsense_firewall_filter.this
}

# The firewall's GUI/SSH from every other Devices host. Matches only TCP 22/80/443 to the firewall's own
# addresses, so DHCP, DNS and NTP to the firewall still pass.
module "devices_block_to_fw_admin" {
  source            = "./modules/rule"
  tier              = "block"
  index             = 3
  sequence_override = 310

  description = "Block Devices to the firewall GUI/SSH"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  src = {
    net = local.interface.devices
  }
  dst = {
    net  = "(self)"
    port = opnsense_firewall_alias.fw_admin_ports.name
  }
}

moved {
  from = opnsense_firewall_filter.devices_block_to_fw_admin
  to   = module.devices_block_to_fw_admin.opnsense_firewall_filter.this
}

# Default allow out, IPv4.
module "devices_allow_ipv4" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 0
  sequence_override = 351

  description = "Default allow LAN to any rule"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
}

moved {
  from = opnsense_firewall_filter.devices_allow_ipv4
  to   = module.devices_allow_ipv4.opnsense_firewall_filter.this
}

import {
  to = module.devices_allow_ipv4.opnsense_firewall_filter.this
  id = "d072f821-f1f1-491b-abc2-47fedfe1dc48"
}

# Devices v6, two rules in this order. Devices are consumer devices, so their internet v6 goes out the
# residential Xfinity line first (Cloudflare and others block HE's datacenter v6). First, v6 to anything
# local (alias LocalIPv6: our HE /48, ULA, link-local, multicast) passes with normal routing, so it isn't
# pushed out the WAN by the second rule.
module "devices_ipv6_to_local_nets" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 1
  sequence_override = 401

  description = "Allow IPv6 to local nets"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
  dst = {
    net = opnsense_firewall_alias.local_ipv6.name
  }
}

moved {
  from = opnsense_firewall_filter.devices_ipv6_to_local_nets
  to   = module.devices_ipv6_to_local_nets.opnsense_firewall_filter.this
}

import {
  to = module.devices_ipv6_to_local_nets.opnsense_firewall_filter.this
  id = "12b85e89-8568-4ba3-9dc3-984459d41479"
}

# Then the rest of Devices v6 is routed by the gateway group `WANv6_XFINITY_FIRST` (Xfinity `WAN_2V6`
# first, HE tunnel as fallback). "Skip rules when gateway is down" stays off: on, this rule would vanish when
# the group is down and Devices v6 would hit the default deny.
module "devices_ipv6_out_xfinity_first" {
  source            = "./modules/rule"
  tier              = "default"
  index             = 2
  sequence_override = 402

  description = "Allow IPv6 out (Xfinity first, HE fallback)"
  interfaces  = [local.interface.devices]
  categories  = [opnsense_firewall_category.devices.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.devices
  }
  source_routing = {
    gateway = "WANv6_XFINITY_FIRST"
  }
}

moved {
  from = opnsense_firewall_filter.devices_ipv6_out_xfinity_first
  to   = module.devices_ipv6_out_xfinity_first.opnsense_firewall_filter.this
}

import {
  to = module.devices_ipv6_out_xfinity_first.opnsense_firewall_filter.this
  id = "af37e4c0-70e9-499e-9011-5bfacd71fe60"
}
