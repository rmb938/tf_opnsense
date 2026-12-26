# Firewall → NAT → Destination NAT on WAN: inbound IPv4 port forwards. See nat-internal.tf for the
# provider gaps (`ip_protocol`, no `categories`). Each forward also gets an automatic pass rule.
# They log, so the filter log shows who connects from the internet.

# Plex remote access, to Plex on TrueNAS (InfraServers).
resource "opnsense_firewall_nat_port_forward" "wan_plex" {
  description = "Plex"
  sequence    = 300
  # categories = [opnsense_firewall_category.wan.id]

  interface   = [local.interface.wan]
  ip_protocol = "inet"
  protocol    = "tcp"

  destination = {
    net  = "(self)"
    port = "32400"
  }

  target = {
    ip   = "192.168.23.40"
    port = "32400"
  }

  log = true
}

import {
  to = opnsense_firewall_nat_port_forward.wan_plex
  id = "84b40ff7-aefd-4627-88d2-e8155e26272d"
}

# BitTorrent listening port, to LivingRoomDesktop on Devices.
resource "opnsense_firewall_nat_port_forward" "wan_torrent" {
  description = "torrent"
  sequence    = 301
  # categories = [opnsense_firewall_category.wan.id]

  interface   = [local.interface.wan]
  ip_protocol = "inet"
  protocol    = "tcp"

  destination = {
    net  = "(self)"
    port = "58538"
  }

  target = {
    ip   = "192.168.26.102"
    port = "58538"
  }

  log = true
}

import {
  to = opnsense_firewall_nat_port_forward.wan_torrent
  id = "f69dd884-0c45-4027-ac5f-4657e5f5f417"
}
