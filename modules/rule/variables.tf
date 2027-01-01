# Inputs exist only for what some rule sets; add one (and pass it to the resource in main.tf) when a rule
# needs it. Every input left null is the provider default.

variable "tier" {
  description = "exception, block or default (see the table in main.tf)."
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

# Block tier only. Reject answers at once (TCP RST, ICMP unreachable), so a blocked client fails fast instead
# of timing out, and DoT falls back to plain DNS quickly. Use `block` (silent drop) only on rules facing the
# internet, where a reply would reach spoofed sources (B47d).
variable "action" {
  description = "block tier: reject (default) or block. Leave unset on the other tiers (always pass)."
  type        = string
  default     = null

  validation {
    condition     = var.tier == "block" ? contains(["reject", "block"], coalesce(var.action, "reject")) : var.action == null
    error_message = "action is only for the block tier, and must be reject or block."
  }
}

variable "description" {
  type = string
}

# A logged pass rule writes one line per new state, a block or reject rule one line per packet.
variable "log" {
  description = "Log the packets this rule handles (filterlog, sent on to Elasticsearch by syslog.tf)."
  type        = bool
  default     = true
  nullable    = false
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
