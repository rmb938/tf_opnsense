# Devices (lan)

# Copies of the automatic anti-lockout rule, as on MANAGEMENT.
resource "opnsense_firewall_filter" "devices_anti_lockout_https" {
  description = "Anti-Lockout Rule"
  sequence    = 313
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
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
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_anti_lockout_https
  id = "a6617733-6a7c-430c-9709-65272dd5f8fb"
}

resource "opnsense_firewall_filter" "devices_anti_lockout_http" {
  description = "Anti-Lockout Rule"
  sequence    = 326
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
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
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_anti_lockout_http
  id = "9b8b06b0-ccd4-4540-99cf-3891d084caf1"
}

# Default allow out, IPv4.
resource "opnsense_firewall_filter" "devices_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 351
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_allow_ipv4
  id = "d072f821-f1f1-491b-abc2-47fedfe1dc48"
}

# Devices v6, two rules in this order. Devices are consumer devices, so their internet v6 goes out the
# residential Xfinity line first (Cloudflare and others block HE's datacenter v6). First, v6 to anything
# local (alias LocalIPv6: our HE /48, ULA, link-local, multicast) passes with normal routing, so it isn't
# pushed out the WAN by the second rule.
resource "opnsense_firewall_filter" "devices_ipv6_to_local_nets" {
  description = "Allow IPv6 to local nets"
  sequence    = 401
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    destination = {
      net = opnsense_firewall_alias.local_ipv6.name
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.devices_ipv6_to_local_nets
  id = "12b85e89-8568-4ba3-9dc3-984459d41479"
}

# Then the rest of Devices v6 is routed by the gateway group `WANv6_XFINITY_FIRST` (Xfinity `WAN_2V6`
# first, HE tunnel as fallback). "Skip rules when gateway is down" stays off: on, this rule would vanish when
# the group is down and Devices v6 would hit the default deny.
resource "opnsense_firewall_filter" "devices_ipv6_out_xfinity_first" {
  description = "Allow IPv6 out (Xfinity first, HE fallback)"
  sequence    = 402
  categories  = [opnsense_firewall_category.devices.id]

  interface = {
    interface = [local.interface.devices]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.devices
    }
    log = false
  }

  source_routing = {
    gateway = "WANv6_XFINITY_FIRST"
  }
}

import {
  to = opnsense_firewall_filter.devices_ipv6_out_xfinity_first
  id = "af37e4c0-70e9-499e-9011-5bfacd71fe60"
}
