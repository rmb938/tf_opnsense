# Floating rules: evaluated before any per-interface rule.

# All IPv4 ping and other ICMP passes on every interface, before any interface rule. Kept on purpose (user,
# 2026-12-25), so firewall checks use TCP, not ping.
module "floating_ipv4_icmp" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 0

  description = "IPv4 ICMP"
  interfaces  = []
  ip_protocol = "inet"
  protocol    = "ICMP"
}

moved {
  from = opnsense_firewall_filter.floating_ipv4_icmp
  to   = module.floating_ipv4_icmp.opnsense_firewall_filter.this
}

import {
  to = module.floating_ipv4_icmp.opnsense_firewall_filter.this
  id = "71e6d6c3-1c85-4313-a144-bb8eade291ab"
}

# Lets every internal network reach the firewall's own resolver on :53 (where the DNS redirect sends it).
# Not logged: one state per query made it ~75% of all filterlog lines (~15/s, 2027-01-01). DNS visibility
# comes from Unbound's reply log instead (syslog.tf, README "Logging").
module "floating_pass_dns_to_self" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 1
  log    = false

  description = "Allow DNS to firewall for All"
  interfaces  = local.internal_interfaces
  categories  = local.internal_categories
  ip_protocol = "inet46"
  protocol    = "TCP/UDP"
  dst = {
    net  = "(self)"
    port = "domain"
  }
}

moved {
  from = opnsense_firewall_filter.floating_pass_dns_to_self
  to   = module.floating_pass_dns_to_self.opnsense_firewall_filter.this
}

import {
  to = module.floating_pass_dns_to_self.opnsense_firewall_filter.this
  id = "97308dc4-fdc8-4dcb-8d1d-66a9b7f6e6ac"
}

# Lets every internal network reach the firewall's NTP server (ansible-bootstrap-role's ntp_servers is
# 192.168.20.254, on MANAGEMENT). Floating, like DNS, so it passes before the per-interface net blocks
# (InfraServers → MANAGEMENT, CloudServers52 → rfc1918) that would otherwise reject it. No NTP redirect
# (user, 2026-12-26): it would break NTS clients (chrony's default since Ubuntu 25.10) for little gain.
module "floating_pass_ntp_to_self" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 2

  description = "Allow NTP to firewall for All"
  interfaces  = local.internal_interfaces
  categories  = local.internal_categories
  ip_protocol = "inet46"
  protocol    = "UDP"
  dst = {
    net  = "(self)"
    port = "ntp"
  }
}

# DNS is forced to the firewall's resolver: two Destination NAT rules on the internal interfaces
# (nat-internal.tf) redirect IPv4 :53 to 127.0.0.1 and IPv6 :53 to the firewall's InfraServers address, and
# these two block whatever isn't redirected: plain
# DNS (:53) and DNS over TLS (:853) to any host but this firewall.
module "floating_block_dns_not_self" {
  source = "./modules/rule"
  tier   = "block"
  index  = 0

  description = "Block DNS not this firewall"
  interfaces  = local.internal_interfaces
  categories  = local.internal_categories
  ip_protocol = "inet46"
  protocol    = "TCP/UDP"
  dst = {
    net    = "(self)"
    invert = true
    port   = "domain"
  }
}

moved {
  from = opnsense_firewall_filter.floating_block_dns_not_self
  to   = module.floating_block_dns_not_self.opnsense_firewall_filter.this
}

import {
  to = module.floating_block_dns_not_self.opnsense_firewall_filter.this
  id = "27ee2b35-71e7-4bd5-b4e9-d90577fe34b1"
}

module "floating_block_dot_not_self" {
  source = "./modules/rule"
  tier   = "block"
  index  = 1

  description = "Block DNS over TLS not this firewall"
  interfaces  = local.internal_interfaces
  categories  = local.internal_categories
  ip_protocol = "inet46"
  protocol    = "TCP/UDP"
  dst = {
    net    = "(self)"
    invert = true
    # OPNsense stores this as its service name `domain-s`, but the provider's port regex doesn't allow a
    # hyphen in names, so it's the number (DNS over TLS, RFC 7858).
    port = "853"
  }
}

moved {
  from = opnsense_firewall_filter.floating_block_dot_not_self
  to   = module.floating_block_dot_not_self.opnsense_firewall_filter.this
}

import {
  to = module.floating_block_dot_not_self.opnsense_firewall_filter.this
  id = "f2c8feef-43b4-4bdb-b2e6-116bda39acde"
}
