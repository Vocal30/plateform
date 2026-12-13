output "node_1_host" {
  description = "VPS hostname (vps-xxxx.vps.ovh.net), usable over SSH"
  value       = module.node_1.host
}

output "node_2_host" {
  description = "VPS hostname (vps-xxxx.vps.ovh.net), usable over SSH"
  value       = module.node_2.host
}

output "node_3_host" {
  description = "Public IP, usable over SSH (user admin)"
  value       = module.node_3.host
}

output "node_4_host" {
  description = "Public IP, usable over SSH (user admin)"
  value       = module.node_4.host
}
output "r2_backup_bucket" {
  description = "R2 bucket for backups"
  value       = module.r2_backup.name
}

output "r2_backup_s3_endpoint" {
  description = "S3 address of the R2 bucket, for backup tools"
  value       = module.r2_backup.s3_endpoint
}
