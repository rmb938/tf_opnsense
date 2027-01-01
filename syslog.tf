# Remote syslog (System > Settings > Logging > Remote): firewall rule hits (filterlog) and OPNsense's audit
# log go to fluent-bit-opnsense on the Elasticsearch VM (proxmox-images ubuntu-noble-lts-amd64-elasticsearch,
# README "OPNsense syslog input"), which routes them to logs-pfsense.log-* and logs-opnsense.audit-*.
#
# TLS on 6514 (RFC 5425) with RFC 5424 lines. syslog-ng checks the server cert against the system trust store
# (the step-ca root is imported in System > Trust) and its name against `hostname`, so this is the FQDN the
# fluent-bit step cert is issued for. fluent-bit requires a client cert that chains to the step-ca root, and
# syslog-ng won't start a TLS destination without one, so `certificate` is OPNsense's own ACME cert from
# step-ca (os-acme-client, EKU serverAuth + clientAuth). It stays ACME-managed and is referenced by its ref id
# (System > Trust > Certificates), not read through the opnsense_trust_cert data source, which would put the
# private key in state.
#
# A renewal replaces the cert files, and syslog-ng only copies them at start, so the ACME cert has an
# automation "Restart System Logging service" (set up in the GUI: the provider has no ACME resources).
resource "opnsense_syslog_destination" "elasticsearch" {
  description = "Elasticsearch (fluent-bit-opnsense): filterlog + audit"
  transport   = "tls4"
  hostname    = "elasticsearch.us-homelab1.hl.rmb938.me"
  port        = 6514
  rfc5424     = true
  certificate = "6ade492db6620" # pfsense.rmb938.me (ACME Client), uuid e6ffd2a3-aa66-4e79-b688-ea1b9b269ebe

  # fluent-bit drops every other program, and Elastic's pfSense pipeline drops programs it doesn't parse.
  # More can follow once the streams for them exist.
  programs = ["filterlog", "audit"]
}
