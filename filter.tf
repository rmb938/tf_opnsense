# Firewall → Rules. Only the rules we made ourselves (the 26.x MVC rules) are managed here. Automatic rules
# (default deny, RFC 4890 ICMPv6, DHCP, bogons/private on WAN, sshlockout, virusprot, the firewall's own
# outbound rules, the pass rules that come with port forwards) belong to OPNsense and the API can't change them.
#
# Interfaces: opt1 = MANAGEMENT, opt2 = InfraServers, lan = Devices, opt3 = CloudServers52 (Packer),
# opt5 = Tailscale. `(self)` = "This Firewall"; a source of `lan`/`optN` = that interface's network.
#
# Order: floating rules first, then per-interface rules, each by `sequence` (it only orders rules within the
# same group, so the numbers don't need to be unique). Every attribute left out here is the provider default.

# Firewall → Categories, by UUID (the categories themselves aren't managed here yet). They only group rules
# in the GUI; they don't change what a rule matches.
locals {
  category = {
    mgmt      = "e365e452-ab28-4ea1-81ea-1b94063ef7c7"
    infra     = "caf39ea9-7cdc-466f-a377-3f8cea915e6a"
    devices   = "29fd48a6-3bc7-4b87-bccb-2acc1068c994"
    packer    = "0f25f469-5b32-4728-9de9-1afb9f0e7923"
    tailscale = "6de38915-f0d9-4809-add6-c1f3e8f4356a"
  }
  internal_interfaces = ["lan", "opt1", "opt2", "opt3"]
}

# ---- Floating ----

# All IPv4 ping and other ICMP passes on every interface, before any interface rule. Kept on purpose (user,
# 2026-12-25), so firewall checks use TCP, not ping.
resource "opnsense_firewall_filter" "floating_ipv4_icmp" {
  description = "IPv4 ICMP"
  sequence    = 111

  interface = {
    interface = []
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "ICMP"
    log         = false
  }
}

# DNS is forced to the firewall's resolver: a Destination NAT rule per internal interface redirects :53 to
# 127.0.0.1, and these two block whatever isn't redirected: plain DNS (:53) and DNS over TLS (:853) to any
# host but this firewall.
resource "opnsense_firewall_filter" "floating_block_dns_not_self" {
  description = "Block Devices DNS not this firewall"
  sequence    = 338
  categories  = [local.category.packer, local.category.devices, local.category.infra, local.category.mgmt]

  interface = {
    interface = local.internal_interfaces
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet46"
    protocol    = "TCP/UDP"
    destination = {
      net    = "(self)"
      invert = true
      port   = "domain"
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "floating_block_dot_not_self" {
  description = "Block Devices DNS over TLS not this firewall"
  sequence    = 338
  categories  = [local.category.packer, local.category.devices, local.category.infra, local.category.mgmt]

  interface = {
    interface = local.internal_interfaces
  }

  filter = {
    action      = "block"
    direction   = "in"
    ip_protocol = "inet46"
    protocol    = "TCP/UDP"
    destination = {
      net    = "(self)"
      invert = true
      # OPNsense stores this as its service name `domain-s`, but the provider's port regex doesn't allow a
      # hyphen in names, so it's the number (DNS over TLS, RFC 7858).
      port = "853"
    }
    log = true
  }
}

# Lets every internal network reach the firewall's own resolver on :53 (where the DNS redirect sends it).
resource "opnsense_firewall_filter" "floating_pass_dns_to_self" {
  description = "Allow DNS to firewall for All"
  sequence    = 601
  categories  = [local.category.packer, local.category.devices, local.category.infra, local.category.mgmt]

  interface = {
    interface = local.internal_interfaces
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet46"
    protocol    = "TCP/UDP"
    destination = {
      net  = "(self)"
      port = "domain"
    }
    log = false
  }
}

# ---- MANAGEMENT (opt1) ----

# Default allow out, v4 + v6.
resource "opnsense_firewall_filter" "mgmt_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 1
  categories  = [local.category.mgmt]

  interface = {
    interface = ["opt1"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = "opt1"
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "mgmt_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 51
  categories  = [local.category.mgmt]

  interface = {
    interface = ["opt1"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "opt1"
    }
    log = true
  }
}

# Copies of the automatic anti-lockout rule (GUI on :443, :80 for the redirect), which is turned off under
# Firewall → Settings → Advanced. They let anything on this network reach the GUI.
resource "opnsense_firewall_filter" "mgmt_anti_lockout_https" {
  description = "Anti-Lockout Rule"
  sequence    = 101
  categories  = [local.category.mgmt]

  interface = {
    interface = ["opt1"]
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
    log = true
  }
}

resource "opnsense_firewall_filter" "mgmt_anti_lockout_http" {
  description = "Anti-Lockout Rule"
  sequence    = 126
  categories  = [local.category.mgmt]

  interface = {
    interface = ["opt1"]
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
    log = true
  }
}

# ---- InfraServers (opt2) ----

# Default allow out, v4 + v6. Servers use the default v6 gateway (the HE tunnel), on purpose.
resource "opnsense_firewall_filter" "infra_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 151
  categories  = [local.category.infra]

  interface = {
    interface = ["opt2"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "opt2"
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "infra_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 201
  categories  = [local.category.infra]

  interface = {
    interface = ["opt2"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = "opt2"
    }
    log = true
  }
}

# ---- CloudServers52 / Packer (opt3) ----

# Default allow out, v4 + v6 (build VMs fetch packages). v6 via the default gateway (HE), on purpose.
resource "opnsense_firewall_filter" "packer_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 251
  categories  = [local.category.packer]

  interface = {
    interface = ["opt3"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "opt3"
    }
    log = true
  }
}

resource "opnsense_firewall_filter" "packer_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 301
  categories  = [local.category.packer]

  interface = {
    interface = ["opt3"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = "opt3"
    }
    log = true
  }
}

# ---- Devices (lan) ----

# Copies of the automatic anti-lockout rule, as on MANAGEMENT.
resource "opnsense_firewall_filter" "devices_anti_lockout_https" {
  description = "Anti-Lockout Rule"
  sequence    = 313
  categories  = [local.category.devices]

  interface = {
    interface = ["lan"]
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
    log = true
  }
}

resource "opnsense_firewall_filter" "devices_anti_lockout_http" {
  description = "Anti-Lockout Rule"
  sequence    = 326
  categories  = [local.category.devices]

  interface = {
    interface = ["lan"]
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
    log = true
  }
}

# Default allow out, IPv4.
resource "opnsense_firewall_filter" "devices_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 351
  categories  = [local.category.devices]

  interface = {
    interface = ["lan"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = "lan"
    }
    log = true
  }
}

# Devices v6, two rules in this order. Devices are consumer devices, so their internet v6 goes out the
# residential Xfinity line first (Cloudflare and others block HE's datacenter v6). First, v6 to anything
# local (alias LocalIPv6: our HE /48, ULA, link-local, multicast) passes with normal routing, so it isn't
# pushed out the WAN by the second rule.
resource "opnsense_firewall_filter" "devices_ipv6_to_local_nets" {
  description = "Allow IPv6 to local nets"
  sequence    = 401
  categories  = [local.category.devices]

  interface = {
    interface = ["lan"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "lan"
    }
    destination = {
      net = opnsense_firewall_alias.local_ipv6.name
    }
    log = true
  }
}

# Then the rest of Devices v6 is routed by the gateway group `WANv6_XFINITY_FIRST` (Xfinity `WAN_2V6`
# first, HE tunnel as fallback). "Skip rules when gateway is down" stays off: on, this rule would vanish when
# the group is down and Devices v6 would hit the default deny.
resource "opnsense_firewall_filter" "devices_ipv6_out_xfinity_first" {
  description = "Allow IPv6 out (Xfinity first, HE fallback)"
  sequence    = 402
  categories  = [local.category.devices]

  interface = {
    interface = ["lan"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "lan"
    }
    log = true
  }

  source_routing = {
    gateway = "WANv6_XFINITY_FIRST"
  }
}

# ---- Tailscale (opt5) ----

# Disabled: kept as they were at import. Whether to delete them is a later PR.
resource "opnsense_firewall_filter" "tailscale_allow_ipv4" {
  enabled     = false
  description = "Default allow LAN to any rule"
  sequence    = 451
  categories  = [local.category.tailscale]

  interface = {
    interface = ["opt5"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = "opt5"
    }
    log = false
  }
}

resource "opnsense_firewall_filter" "tailscale_allow_ipv6" {
  enabled     = false
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 501
  categories  = [local.category.tailscale]

  interface = {
    interface = ["opt5"]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = "opt5"
    }
    log = false
  }
}

# ---- Imports (2026-12-26) ----

import {
  to = opnsense_firewall_filter.floating_ipv4_icmp
  id = "71e6d6c3-1c85-4313-a144-bb8eade291ab"
}
import {
  to = opnsense_firewall_filter.floating_block_dns_not_self
  id = "27ee2b35-71e7-4bd5-b4e9-d90577fe34b1"
}
import {
  to = opnsense_firewall_filter.floating_block_dot_not_self
  id = "f2c8feef-43b4-4bdb-b2e6-116bda39acde"
}
import {
  to = opnsense_firewall_filter.floating_pass_dns_to_self
  id = "97308dc4-fdc8-4dcb-8d1d-66a9b7f6e6ac"
}
import {
  to = opnsense_firewall_filter.mgmt_allow_ipv4
  id = "4a6c1979-c8e8-4640-8007-d552dc4564d0"
}
import {
  to = opnsense_firewall_filter.mgmt_allow_ipv6
  id = "b301dd80-d1ef-4de4-bbf5-b78578de9444"
}
import {
  to = opnsense_firewall_filter.mgmt_anti_lockout_https
  id = "2ac21bdc-e7dd-4dd0-92f6-2cda5339fee2"
}
import {
  to = opnsense_firewall_filter.mgmt_anti_lockout_http
  id = "3e543796-e11d-4408-8451-d88872aa4169"
}
import {
  to = opnsense_firewall_filter.infra_allow_ipv6
  id = "61b90612-ae59-41df-94f8-20a89ff95186"
}
import {
  to = opnsense_firewall_filter.infra_allow_ipv4
  id = "ff6365d5-a859-4348-bbc9-9841de39f470"
}
import {
  to = opnsense_firewall_filter.packer_allow_ipv6
  id = "7e346de9-ec10-4957-bf5d-85ecea82c45f"
}
import {
  to = opnsense_firewall_filter.packer_allow_ipv4
  id = "b9ea39ac-4328-432b-88af-697521e53032"
}
import {
  to = opnsense_firewall_filter.devices_anti_lockout_https
  id = "a6617733-6a7c-430c-9709-65272dd5f8fb"
}
import {
  to = opnsense_firewall_filter.devices_anti_lockout_http
  id = "9b8b06b0-ccd4-4540-99cf-3891d084caf1"
}
import {
  to = opnsense_firewall_filter.devices_allow_ipv4
  id = "d072f821-f1f1-491b-abc2-47fedfe1dc48"
}
import {
  to = opnsense_firewall_filter.devices_ipv6_to_local_nets
  id = "12b85e89-8568-4ba3-9dc3-984459d41479"
}
import {
  to = opnsense_firewall_filter.devices_ipv6_out_xfinity_first
  id = "af37e4c0-70e9-499e-9011-5bfacd71fe60"
}
import {
  to = opnsense_firewall_filter.tailscale_allow_ipv4
  id = "fdfd7fd2-8408-4141-b085-67a18d0fb1fe"
}
import {
  to = opnsense_firewall_filter.tailscale_allow_ipv6
  id = "ab6ed502-bd87-48c7-b71a-815b452213ac"
}
