# Firewall → NAT → Destination NAT on the internal interfaces. Layout and conventions as in filter.tf;
# every attribute left out is the provider default.
#
# Provider 0.28.0 gaps for opnsense_firewall_nat_port_forward (the d_nat API has both fields):
# - `ip_protocol` takes only inet/inet6. The GUI-made rules had it blank ("any"), which pf leaves out of the
#   rdr rule, so pf takes the family from the IPv4 target and they were already IPv4-only. The import set
#   them to `inet` explicitly (2026-12-26).
# - No `categories`: every apply clears a port forward's GUI categories. Once the provider adds the
#   attribute, uncomment the `categories` lines here and in nat-wan.tf.

# Sends every IPv4 DNS query (:53) aimed at another server to the firewall's own resolver, so clients that
# hard-code a public resolver still use ours. Pairs with the floating DNS/DoT blocks in filter-floating.tf.
resource "opnsense_firewall_nat_port_forward" "internal_dns_redirect" {
  description = "devices for opnsense dns"
  sequence    = 200
  # categories = local.internal_categories

  interface   = local.internal_interfaces
  ip_protocol = "inet"
  protocol    = "tcp/udp"

  destination = {
    invert = true
    net    = "(self)"
    port   = "domain"
  }

  target = {
    ip = "127.0.0.1"
  }
}

import {
  to = opnsense_firewall_nat_port_forward.internal_dns_redirect
  id = "4ce223f1-41bb-4a3d-b1f3-0711a308d2f1"
}

# The same redirect for IPv6 :53. Without it the floating DNS block (inet46) drops v6 queries to public
# resolvers, so clients time out before falling back, instead of being answered like v4.
# The target can't be ::1: "You cannot NAT to [::1] (the IPv6 localhost) or any other link-local addresses.
# IPv6 requires routable addresses for NAT" (docs.opnsense.org/manual/nat.html, Destination NAT). So it's
# the firewall's static HE address on InfraServers. Unbound must keep listening on that interface (Services →
# Unbound DNS → Network Interfaces) and its access lists must cover every internal v6 network. Replies are
# rewritten back to the address the client asked, as for v4.
resource "opnsense_firewall_nat_port_forward" "internal_dns_redirect_v6" {
  description = "IPv6 devices for opnsense dns"
  sequence    = 201
  # categories = local.internal_categories

  interface   = local.internal_interfaces
  ip_protocol = "inet6"
  protocol    = "tcp/udp"

  destination = {
    invert = true
    net    = "(self)"
    port   = "domain"
  }

  target = {
    ip = "2001:470:c14c:1::1"
  }
}
