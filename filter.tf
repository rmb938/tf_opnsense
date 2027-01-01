# Firewall → Rules, one file per interface: filter-<interface>.tf, plus filter-floating.tf. Only the rules
# we made ourselves (the 26.x MVC rules) are managed here. Automatic rules (default deny, RFC 4890 ICMPv6,
# DHCP, bogons/private on WAN, sshlockout, virusprot, the firewall's own outbound rules, the pass rules that
# come with port forwards) belong to OPNsense and the API can't change them.
#
# Interfaces: see `local.interface` below. `(self)` = "This Firewall".
#
# Order: floating rules first, then per-interface rules, each by `sequence` (it only orders rules within the
# same group, so the numbers don't need to be unique). Every attribute left out is the provider default.
#
# Rule order within a group (first match wins), always in three layers:
#   1. specific pass rules: the exceptions (a host, a port, the firewall's GUI from one machine);
#   2. block rules (action reject on our internal interfaces; the WAN keeps OPNsense's silent default deny);
#   3. broad pass rules: the default allows that let the rest out to the internet.
# Every rule is a `modules/rule` call: its `tier` (exception, block, default) picks the sequence range
# (10,000+, 50,000+, 900,000+), the action and logging, and `index` orders rules within a tier (B47).
# Never put an exception below a block, even one that looks unrelated: `(self)` also covers the firewall's
# addresses in every other VLAN, so a net block (e.g. Devices → MANAGEMENT) catches a GUI allow to
# 192.168.20.254 first (B22b, #11).
#
# Logging: every rule logs (pass, block and reject), except "Allow DNS to firewall for All" (filter-floating.tf),
# so Elasticsearch has a record of each connection (syslog.tf). pf logs a pass rule once per new state and a
# block rule once per packet. Measured 2027-01-01: ~5 lines/s without the DNS rule, ~21 with it. OPNsense's
# automatic rules log through Firewall → Settings, Logging tab, "Default pass" and "Default block" (both on);
# the provider has no resource for them, so they're set in the GUI (README "Logging").
# The `import {}` blocks next to each rule record its UUID from the import (2026-12-26).

# Each rule's `categories` point at categories.tf (GUI grouping only).
locals {
  # OPNsense's interface IDs (Interfaces → Assignments). Use these, never the bare `optN`, so a rule can't
  # name the wrong network. As a source or destination `net`, the ID means that interface's network.
  interface = {
    mgmt      = "opt1" # MANAGEMENT
    infra     = "opt2" # InfraServers
    devices   = "lan"  # Devices
    packer    = "opt3" # CloudServers52
    tailscale = "opt5" # Tailscale
    wan       = "wan"  # WAN (v4 default gateway WAN_DHCP)
    wan2      = "opt6" # WAN_2 (Xfinity; v4 WAN_2_DHCP, v6 WAN_2V6)
  }
  internal_interfaces = [local.interface.devices, local.interface.mgmt, local.interface.infra, local.interface.packer]
  internal_categories = [
    opnsense_firewall_category.devices.id,
    opnsense_firewall_category.mgmt.id,
    opnsense_firewall_category.infra.id,
    opnsense_firewall_category.packer.id,
  ]
}
