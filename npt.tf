# Firewall → NAT → NPTv6.

# The internal networks are numbered from the HE tunnel's /60 (default v6 gateway WANV6_TUNNELV6). When v6
# leaves through WAN_2 (Xfinity: the Devices v6 rule's gateway group `WANv6_XFINITY_FIRST`, or failover),
# this rewrites the HE prefix to Xfinity's /60 one-to-one, so replies come back through Xfinity. Devices
# use Xfinity on purpose: residential v6 avoids Cloudflare blocks that hit HE's datacenter v6 (user,
# 2026-12-25).
resource "opnsense_firewall_nat_npt" "wan2_he_to_xfinity" {
  description = "HE /60 → Xfinity /60"
  sequence    = 100
  categories  = [opnsense_firewall_category.wan.id]

  interface       = local.interface.wan2
  internal_prefix = "2001:470:c14c::/60"
  external_prefix = "2601:444:700:f1f0::/60"
}

import {
  to = opnsense_firewall_nat_npt.wan2_he_to_xfinity
  id = "3009ad32-b587-423c-824b-aba852d98059"
}
