output "name" {
  value = cloudflare_r2_bucket.this.name
}

output "s3_endpoint" {
  value = "https://${var.account_id}.r2.cloudflarestorage.com" # S3 address for backup tools
}
