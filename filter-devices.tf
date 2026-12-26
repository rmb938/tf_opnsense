# Devices (lan)

# B22 (inter-VLAN default deny): what Devices may reach in the other VLANs and on the firewall itself.
# Sequences 301–310 sit above the anti-lockout pair and the default allow: the allows first, then logged
# blocks (306–308, 310) that make them the only way from Devices into InfraServers, MANAGEMENT,
# CloudServers52 and the firewall's GUI/SSH. Everything else (the internet, DHCP and DNS to the firewall)
# still reaches the default allow or the automatic/floating rules. v4 only: Devices have no stable v6
# addresses, so v6 host allows wait until they do, and the v6 blocks come in a later PR.

# The admin desktop reaches everything: every VLAN (SSH to VMs, TrueNAS UI, IPMI on MANAGEMENT, Packer
# build VMs on CloudServers52 over SSH) and the firewall's GUI/SSH. First, so no later Devices rule can lock
# it out.
resource "opnsense_firewall_filter" "devices_magic_pie_to_any" {
  description = "magic-pie (admin desktop) to anything"
  sequence    = 301
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = opnsense_firewall_alias.magic_pie.name
    }
    log = false
  }
}

# The firewall's GUI/SSH from the living room desktop: with magic-pie (rule 301) the way in when the
# internet, and so Tailscale, is down. Not from every Devices host, since the GUI has no 2FA yet.
# Above the blocks, not just above 310: `(self)` includes the firewall's addresses in the other VLANs (the
# GUI is used at 192.168.20.254 on MANAGEMENT), which the net blocks 306–308 would catch first.
resource "opnsense_firewall_filter" "devices_living_room_desktop_to_fw_admin" {
  description = "LivingRoomDesktop to the firewall GUI/SSH"
  sequence    = 302
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    source = {
      net = opnsense_firewall_alias.living_room_desktop.name
    }
    destination = {
      net  = "(self)"
      port = opnsense_firewall_alias.fw_admin_ports.name
    }
    log = false
  }
}

# Apps via the HAProxy t1 VIP on InfraServers.
resource "opnsense_firewall_filter" "devices_to_haproxy_t1" {
  description = "Devices to the HAProxy t1 VIP (HTTP/HTTPS)"
  sequence    = 303
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    source = {
      net = local.interface.devices
    }
    destination = {
      net  = "192.168.23.46"
      port = opnsense_firewall_alias.web_ports.name
    }
    log = false
  }
}

# Plex on TrueNAS.
resource "opnsense_firewall_filter" "devices_to_plex" {
  description = "Devices to Plex on TrueNAS"
  sequence    = 304
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    source = {
      net = local.interface.devices
    }
    destination = {
      net  = "192.168.23.40"
      port = "32400"
    }
    log = false
  }
}

# SMB to TrueNAS, only from the living room desktop (Windows uploads).
resource "opnsense_firewall_filter" "devices_living_room_desktop_to_truenas_smb" {
  description = "LivingRoomDesktop to TrueNAS SMB"
  sequence    = 305
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    source = {
      net = opnsense_firewall_alias.living_room_desktop.name
    }
    destination = {
      net  = "192.168.23.40"
      port = "445"
    }
    log = false
  }
}

# Nothing else from Devices reaches the other VLANs: not the rest of InfraServers (OpenBao, Consul,
# TrueNAS UI), MANAGEMENT (IPMI) or the Packer build VMs. Logged, so a missing exception shows in Live View.
resource "opnsense_firewall_filter" "devices_block_to_infra" {
  description = "Block Devices to InfraServers"
  sequence    = 306
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    destination = {
      net = local.interface.infra
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "devices_block_to_mgmt" {
  description = "Block Devices to MANAGEMENT"
  sequence    = 307
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    destination = {
      net = local.interface.mgmt
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "devices_block_to_packer" {
  description = "Block Devices to CloudServers52"
  sequence    = 308
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    destination = {
      net = local.interface.packer
    }
    log = true
  }
}

# The firewall's GUI/SSH from every other Devices host. Matches only TCP 22/80/443 to the firewall's own
# addresses, so DHCP, DNS and NTP to the firewall still pass.
resource "opnsense_firewall_filter" "devices_block_to_fw_admin" {
  description = "Block Devices to the firewall GUI/SSH"
  sequence    = 310
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    source = {
      net = local.interface.devices
    }
    destination = {
      net  = "(self)"
      port = opnsense_firewall_alias.fw_admin_ports.name
    }
    log = true
  }
}

# Copies of the automatic anti-lockout rule, as on MANAGEMENT. Disabled by B22 (rules 301 and 309 are the
# way in now, and rule 310 would shadow them anyway); delete after a few quiet days.
resource "opnsense_firewall_filter" "devices_anti_lockout_https" {
  enabled     = false
  description = "Anti-Lockout Rule"
  sequence    = 313
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    destination = {
      net  = "(self)"
      port = "https"
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_anti_lockout_https
  id = "a6617733-6a7c-430c-9709-65272dd5f8fb"
}

resource "opnsense_firewall_filter" "devices_anti_lockout_http" {
  enabled     = false
  description = "Anti-Lockout Rule"
  sequence    = 326
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "TCP"
    destination = {
      net  = "(self)"
      port = "http"
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_anti_lockout_http
  id = "9b8b06b0-ccd4-4540-99cf-3891d084caf1"
}

# Default allow out, IPv4.
resource "opnsense_firewall_filter" "devices_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 351
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_allow_ipv4
  id = "d072f821-f1f1-491b-abc2-47fedfe1dc48"
}

# Devices v6, two rules in this order. Devices are consumer devices, so their internet v6 goes out the
# residential Xfinity line first (Cloudflare and others block HE's datacenter v6). First, v6 to anything
# local (alias LocalIPv6: our HE /48, ULA, link-local, multicast) passes with normal routing, so it isn't
# pushed out the WAN by the second rule.
resource "opnsense_firewall_filter" "devices_ipv6_to_local_nets" {
  description = "Allow IPv6 to local nets"
  sequence    = 401
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    destination = {
      net = opnsense_firewall_alias.local_ipv6.name
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_ipv6_to_local_nets
  id = "12b85e89-8568-4ba3-9dc3-984459d41479"
}

# Then the rest of Devices v6 is routed by the gateway group `WANv6_XFINITY_FIRST` (Xfinity `WAN_2V6`
# first, HE tunnel as fallback). "Skip rules when gateway is down" stays off: on, this rule would vanish when
# the group is down and Devices v6 would hit the default deny.
resource "opnsense_firewall_filter" "devices_ipv6_out_xfinity_first" {
  description = "Allow IPv6 out (Xfinity first, HE fallback)"
  sequence    = 402
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    log = false
  }

  source_routing = {
    gateway = "WANv6_XFINITY_FIRST"
  }
}

import {
  to = opnsense_firewall_filter.devices_ipv6_out_xfinity_first
  id = "af37e4c0-70e9-499e-9011-5bfacd71fe60"
}
