# Backups live outside the cluster they protect: etcd snapshots, databases, volumes
module "r2_backup" {
  source     = "../modules/cloudflare-r2"
  account_id = "2a4ce92f7414a0b3f4577bece34c4b95" # not a secret: shown in every dashboard URL
  name       = "plateform-backups"
}

# Loki's logs, kept outside the cluster: no key can delete them before 7 days
module "r2_logs" {
  source       = "../modules/cloudflare-r2"
  account_id   = "2a4ce92f7414a0b3f4577bece34c4b95"
  name         = "plateform-logs"
  lock_seconds = 7 * 86400 # 7 days
  lock_prefix  = "fake/"   # Loki's chunks (single tenant); the index stays deletable
}