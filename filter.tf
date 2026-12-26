# Firewall → Rules, one file per interface: filter-<interface>.tf, plus filter-floating.tf. Only the rules
# we made ourselves (the 26.x MVC rules) are managed here. Automatic rules (default deny, RFC 4890 ICMPv6,
# DHCP, bogons/private on WAN, sshlockout, virusprot, the firewall's own outbound rules, the pass rules that
# come with port forwards) belong to OPNsense and the API can't change them.
#
# Interfaces: see `local.interface` below. `(self)` = "This Firewall".
#
# Order: floating rules first, then per-interface rules, each by `sequence` (it only orders rules within the
# same group, so the numbers don't need to be unique). Every attribute left out is the provider default.
# The `import {}` blocks next to each rule record its UUID from the import (2026-12-26).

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

  # OPNsense's interface IDs (Interfaces → Assignments). Use these, never the bare `optN`, so a rule can't
  # name the wrong network. As a source or destination `net`, the ID means that interface's network.
  interface = {
    mgmt      = "opt1" # MANAGEMENT
    infra     = "opt2" # InfraServers
    devices   = "lan"  # Devices
    packer    = "opt3" # CloudServers52
    tailscale = "opt5" # Tailscale
  }
  internal_interfaces = [local.interface.devices, local.interface.mgmt, local.interface.infra, local.interface.packer]
}
