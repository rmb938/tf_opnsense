# Firewall → NAT → Destination NAT on WAN and WAN_2: inbound IPv4 port forwards. See nat-internal.tf for
# the provider gaps (`ip_protocol`, no `categories`). Each forward also gets an automatic pass rule.
# They log, so the filter log shows who connects from the internet.
#
# Both WANs are in one forward's interface list rather than in a copy per WAN: OPNsense splits a
# multi-interface rule into one rdr + one pass rule per interface (core Rule.php reader()), and each pass
# rule gets that interface's own `reply-to` (FilterRule.php convertReplyTo()), so replies to a connection
# that came in on WAN_2 go back out WAN_2. That holds only for the "Register rule" pass option (the provider
# doesn't expose it; check the forward's "Filter rule association" in the GUI); with "Pass" (`rdr pass`)
# there is no filter rule and so no reply-to.

# Plex remote access, to Plex on TrueNAS (InfraServers).
resource "opnsense_firewall_nat_port_forward" "wan_plex" {
  description = "Plex"
  sequence    = 300
  # categories = [opnsense_firewall_category.wan.id]

  interface   = [local.interface.wan, local.interface.wan2]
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

  interface   = [local.interface.wan, local.interface.wan2]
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
