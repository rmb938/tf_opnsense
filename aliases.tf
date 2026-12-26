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
