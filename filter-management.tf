# MANAGEMENT (opt1)

# Default allow out, v4 + v6.
resource "opnsense_firewall_filter" "mgmt_allow_ipv4" {
  description = "Default allow LAN to any rule"
  sequence    = 1
  categories  = [opnsense_firewall_category.mgmt.id]

  interface = {
    interface = [local.interface.mgmt]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet"
    protocol    = "any"
    source = {
      net = local.interface.mgmt
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.mgmt_allow_ipv4
  id = "4a6c1979-c8e8-4640-8007-d552dc4564d0"
}

resource "opnsense_firewall_filter" "mgmt_allow_ipv6" {
  description = "Default allow LAN IPv6 to any rule"
  sequence    = 51
  categories  = [opnsense_firewall_category.mgmt.id]

  interface = {
    interface = [local.interface.mgmt]
  }

  filter = {
    action      = "pass"
    direction   = "in"
    ip_protocol = "inet6"
    protocol    = "any"
    source = {
      net = local.interface.mgmt
    }
    log = false
  }
}

import {
  to = opnsense_firewall_filter.mgmt_allow_ipv6
  id = "b301dd80-d1ef-4de4-bbf5-b78578de9444"
}

# Copies of the automatic anti-lockout rule (GUI on :443, :80 for the redirect), which is turned off under
# Firewall → Settings → Advanced. They let anything on this network reach the GUI.
resource "opnsense_firewall_filter" "mgmt_anti_lockout_https" {
  description = "Anti-Lockout Rule"
  sequence    = 101
  categories  = [opnsense_firewall_category.mgmt.id]

  interface = {
    interface = [local.interface.mgmt]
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
  to = opnsense_firewall_filter.mgmt_anti_lockout_https
  id = "2ac21bdc-e7dd-4dd0-92f6-2cda5339fee2"
}

resource "opnsense_firewall_filter" "mgmt_anti_lockout_http" {
  description = "Anti-Lockout Rule"
  sequence    = 126
  categories  = [opnsense_firewall_category.mgmt.id]

  interface = {
    interface = [local.interface.mgmt]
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
  to = opnsense_firewall_filter.mgmt_anti_lockout_http
  id = "3e543796-e11d-4408-8451-d88872aa4169"
}
