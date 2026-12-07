output "node_1_host" {
  description = "VPS hostname (vps-xxxx.vps.ovh.net), usable over SSH"
  value       = module.node_1.host
}
