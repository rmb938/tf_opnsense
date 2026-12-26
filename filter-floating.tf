# Floating rules: evaluated before any per-interface rule.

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

import {
  to = opnsense_firewall_filter.floating_ipv4_icmp
  id = "71e6d6c3-1c85-4313-a144-bb8eade291ab"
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

import {
  to = opnsense_firewall_filter.floating_block_dns_not_self
  id = "27ee2b35-71e7-4bd5-b4e9-d90577fe34b1"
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

import {
  to = opnsense_firewall_filter.floating_block_dot_not_self
  id = "f2c8feef-43b4-4bdb-b2e6-116bda39acde"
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

import {
  to = opnsense_firewall_filter.floating_pass_dns_to_self
  id = "97308dc4-fdc8-4dcb-8d1d-66a9b7f6e6ac"
}
