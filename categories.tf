# Firewall → Categories. One per internal network plus one for the uplinks, so the GUI can group and colour
# its rules. They don't change what a rule matches. `auto` (delete when unused) stays at its default, false.

resource "opnsense_firewall_category" "mgmt" {
  name  = "Management"
  color = "f9f06b"
}

import {
  to = opnsense_firewall_category.mgmt
  id = "e365e452-ab28-4ea1-81ea-1b94063ef7c7"
}

resource "opnsense_firewall_category" "infra" {
  name  = "InfraServers"
  color = "26a269"
}

import {
  to = opnsense_firewall_category.infra
  id = "caf39ea9-7cdc-466f-a377-3f8cea915e6a"
}

resource "opnsense_firewall_category" "devices" {
  name  = "Devices"
  color = "1c71d8"
}

import {
  to = opnsense_firewall_category.devices
  id = "29fd48a6-3bc7-4b87-bccb-2acc1068c994"
}

resource "opnsense_firewall_category" "packer" {
  name  = "CloudServers52"
  color = "8ff0a4"
}

import {
  to = opnsense_firewall_category.packer
  id = "0f25f469-5b32-4728-9de9-1afb9f0e7923"
}

resource "opnsense_firewall_category" "tailscale" {
  name  = "tailscale"
  color = "000000"
}

import {
  to = opnsense_firewall_category.tailscale
  id = "6de38915-f0d9-4809-add6-c1f3e8f4356a"
}

# For the rules on the uplinks (WAN, WAN_2): port forwards and NPTv6.
resource "opnsense_firewall_category" "wan" {
  name  = "WAN"
  color = "e01b24"
}

import {
  to = opnsense_firewall_category.wan
  id = "1584f347-1882-42f3-840f-3b90999c06cf"
}
