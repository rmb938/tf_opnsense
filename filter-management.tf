# MANAGEMENT (opt1)

# Copies of the automatic anti-lockout rule (GUI on :443, :80 for the redirect), which is turned off under
# Firewall → Settings → Advanced. They let anything on this network reach the GUI. Disabled by B22: the GUI
# is reached from Devices (magic-pie, LivingRoomDesktop) and the tailnet, not from .20; delete after a few
# quiet days.
module "mgmt_anti_lockout_https" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 0

  enabled     = false
  description = "Anti-Lockout Rule"
  interfaces  = [local.interface.mgmt]
  categories  = [opnsense_firewall_category.mgmt.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  dst = {
    net  = "(self)"
    port = "https"
  }
}

moved {
  from = opnsense_firewall_filter.mgmt_anti_lockout_https
  to   = module.mgmt_anti_lockout_https.opnsense_firewall_filter.this
}

import {
  to = module.mgmt_anti_lockout_https.opnsense_firewall_filter.this
  id = "2ac21bdc-e7dd-4dd0-92f6-2cda5339fee2"
}

module "mgmt_anti_lockout_http" {
  source = "./modules/rule"
  tier   = "exception"
  index  = 1

  enabled     = false
  description = "Anti-Lockout Rule"
  interfaces  = [local.interface.mgmt]
  categories  = [opnsense_firewall_category.mgmt.id]
  ip_protocol = "inet"
  protocol    = "TCP"
  dst = {
    net  = "(self)"
    port = "http"
  }
}

moved {
  from = opnsense_firewall_filter.mgmt_anti_lockout_http
  to   = module.mgmt_anti_lockout_http.opnsense_firewall_filter.this
}

import {
  to = module.mgmt_anti_lockout_http.opnsense_firewall_filter.this
  id = "3e543796-e11d-4408-8451-d88872aa4169"
}

# Default allow out, v4 + v6. Disabled by B22: nothing on MANAGEMENT (IPMI) opens connections, so the
# logged default deny blocks .20 → anywhere, internet included (firmware is uploaded by hand). DNS and NTP to
# the firewall still pass (floating).
module "mgmt_allow_ipv4" {
  source = "./modules/rule"
  tier   = "default"
  index  = 0

  enabled     = false
  description = "Default allow LAN to any rule"
  interfaces  = [local.interface.mgmt]
  categories  = [opnsense_firewall_category.mgmt.id]
  ip_protocol = "inet"
  protocol    = "any"
  src = {
    net = local.interface.mgmt
  }
}

moved {
  from = opnsense_firewall_filter.mgmt_allow_ipv4
  to   = module.mgmt_allow_ipv4.opnsense_firewall_filter.this
}

import {
  to = module.mgmt_allow_ipv4.opnsense_firewall_filter.this
  id = "4a6c1979-c8e8-4640-8007-d552dc4564d0"
}

module "mgmt_allow_ipv6" {
  source = "./modules/rule"
  tier   = "default"
  index  = 1

  enabled     = false
  description = "Default allow LAN IPv6 to any rule"
  interfaces  = [local.interface.mgmt]
  categories  = [opnsense_firewall_category.mgmt.id]
  ip_protocol = "inet6"
  protocol    = "any"
  src = {
    net = local.interface.mgmt
  }
}

moved {
  from = opnsense_firewall_filter.mgmt_allow_ipv6
  to   = module.mgmt_allow_ipv6.opnsense_firewall_filter.this
}

import {
  to = module.mgmt_allow_ipv6.opnsense_firewall_filter.this
  id = "b301dd80-d1ef-4de4-bbf5-b78578de9444"
}
