# Firewall → Aliases. Only aliases we made ourselves are managed here. Built-ins (bogons, bogonsv6,
# sshlockout, virusprot and the per-interface `__*_network` aliases) belong to OPNsense.

# IPv6 destinations that stay inside the homelab. DEVICES v6 has two rules: "Allow IPv6 to local nets" (to this
# alias, normal routing) and then "Allow IPv6 out" with route-to the `WANv6_XFINITY_FIRST` gateway group. Without
# this alias, v6 traffic from Devices to other VLANs, link-local and multicast would match the route-to rule
# and be sent out the WAN.
#   2001:470:c14c::/48  our HE tunnel prefix (every VLAN's v6 is in it; NPTv6 maps a /60 of it on WAN_2)
#   fc00::/7            unique local addresses
#   fe80::/10           link-local
#   ff00::/8            multicast
resource "opnsense_firewall_alias" "local_ipv6" {
  name = "LocalIPv6"
  type = "network"
  content = [
    "2001:470:c14c::/48",
    "fc00::/7",
    "fe80::/10",
    "ff00::/8",
  ]
}

import {
  to = opnsense_firewall_alias.local_ipv6
  id = "196584c2-07d7-4f88-b14b-3e4ff5cb86cc"
}

# B22 (inter-VLAN default deny) aliases. Alias names allow only letters, digits and underscores, so the
# desktop's hostname magic-pie is `magic_pie`.

# The admin desktop (static DHCP lease on Devices). It may reach every VLAN and the firewall's GUI/SSH:
# SSH to VMs, TrueNAS UI, IPMI, Packer builds over SSH to CloudServers52.
resource "opnsense_firewall_alias" "magic_pie" {
  name        = "magic_pie"
  type        = "host"
  description = "magic-pie, the admin desktop (static lease)"
  content     = ["192.168.26.195"]
}

# The living room desktop (DHCP reservation on Devices). The only Devices host allowed SMB to TrueNAS
# (Windows uploads), and the second way into the firewall GUI/SSH when the internet, and so Tailscale, is down.
resource "opnsense_firewall_alias" "living_room_desktop" {
  name        = "LivingRoomDesktop"
  type        = "host"
  description = "Living room desktop (DHCP reservation)"
  content     = ["192.168.26.102"]
}

# Every private IPv4 range (RFC 1918). CloudServers52 blocks all of it, so a Packer build VM reaches only the
# internet and the firewall's DNS: it can't reach the other VLANs, the firewall's own addresses, or any
# private network added later.
resource "opnsense_firewall_alias" "rfc1918" {
  name        = "rfc1918"
  type        = "network"
  description = "Private IPv4 ranges (RFC 1918)"
  content     = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
}

# A rule's port field takes one port, range or alias, so port lists are aliases.
# The firewall's own admin services: SSH, GUI over HTTP (redirects to HTTPS) and HTTPS, plus the node
# exporter (os-node_exporter, 9100: plain HTTP, no auth, so only Prometheus may reach it; see
# filter-infraservers.tf). MANAGEMENT and Tailscale have no block on this alias, so they still reach all four.
resource "opnsense_firewall_alias" "fw_admin_ports" {
  name        = "fw_admin_ports"
  type        = "port"
  description = "Firewall GUI/SSH and node exporter ports"
  content     = ["22", "80", "443", "9100"]
}

# HTTP and HTTPS, for the HAProxy t1 VIP.
resource "opnsense_firewall_alias" "web_ports" {
  name        = "web_ports"
  type        = "port"
  description = "HTTP and HTTPS"
  content     = ["80", "443"]
}
