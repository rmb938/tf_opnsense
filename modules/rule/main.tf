# One OPNsense filter rule (Firewall → Rules), placed by tier so the rule order in `filter.tf` (exceptions,
# then blocks, then default allows) holds by construction:
#
#   tier        sequence            action  log
#   exception    10,000 + 10*index  pass    false
#   block        50,000 + 10*index  block   true
#   default     900,000 + 10*index  pass    false
#
# `index` orders rules within a tier of the same group (one interface, or floating). The step of 10 leaves
# room to put a quick GUI rule between two of ours. OPNsense's maximum sequence is 999,999.
# Direction is always `in`. Every input left null is the provider default. Inputs exist only for what some
# rule sets; add one (and pass it to the resource) when a rule needs it.

terraform {
  required_providers {
    opnsense = {
      source = "browningluke/opnsense"
    }
  }
}

variable "tier" {
  description = "exception, block or default (see the table above)."
  type        = string

  validation {
    condition     = contains(["exception", "block", "default"], var.tier)
    error_message = "tier must be exception, block or default."
  }
}

variable "index" {
  description = "Position within the tier: 0–999 for exception and block, 0–9999 for default."
  type        = number

  validation {
    condition     = var.index >= 0 && floor(var.index) == var.index && var.index <= (var.tier == "default" ? 9999 : 999)
    error_message = "index must be a whole number, 0–999 (exception, block) or 0–9999 (default)."
  }
}

# Temporary (B47a/b/c): keeps a rule at its old sequence while the renumber goes out in steps. Remove when
# no rule sets it.
variable "sequence_override" {
  description = "Use this sequence instead of the tier's. Temporary, for the renumber only."
  type        = number
  default     = null
}

variable "description" {
  type = string
}

variable "interfaces" {
  description = "Interface IDs (filter.tf `local.interface`). Several = a floating rule on those; [] = floating on all."
  type        = list(string)
}

variable "categories" {
  type    = list(string)
  default = null
}

variable "enabled" {
  type    = bool
  default = null
}

variable "ip_protocol" {
  description = "inet (IPv4), inet6 (IPv6) or inet46 (both)."
  type        = string

  validation {
    condition     = contains(["inet", "inet6", "inet46"], var.ip_protocol)
    error_message = "ip_protocol must be inet, inet6 or inet46."
  }
}

variable "protocol" {
  description = "any, TCP, UDP, TCP/UDP, ICMP, ..."
  type        = string
}

# Match source and destination (`filter.source` / `filter.destination`). Not named `source`: that's a
# reserved module argument.
variable "src" {
  type = object({
    net = string
  })
  default = null
}

variable "dst" {
  type = object({
    net    = optional(string)
    invert = optional(bool)
    port   = optional(string)
  })
  default = null
}

# Policy routing (`source_routing.gateway`): a gateway or gateway group name.
variable "gateway" {
  type    = string
  default = null
}

locals {
  base = {
    exception = 10000
    block     = 50000
    default   = 900000
  }
}

resource "opnsense_firewall_filter" "this" {
  description = var.description
  sequence    = coalesce(var.sequence_override, local.base[var.tier] + 10 * var.index)
  categories  = var.categories
  enabled     = var.enabled

  interface = {
    interface = var.interfaces
  }

  filter = {
    action      = var.tier == "block" ? "block" : "pass"
    direction   = "in"
    ip_protocol = var.ip_protocol
    protocol    = var.protocol
    source      = var.src
    destination = var.dst
    log         = var.tier == "block"
  }

  source_routing = var.gateway == null ? null : {
    gateway = var.gateway
  }
}

output "id" {
  description = "The rule's UUID."
  value       = opnsense_firewall_filter.this.id
}

output "sequence" {
  value = opnsense_firewall_filter.this.sequence
}
