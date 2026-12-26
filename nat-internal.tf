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
