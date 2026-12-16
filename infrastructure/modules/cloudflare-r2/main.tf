resource "cloudflare_r2_bucket" "this" {
  account_id   = var.account_id
  name         = var.name
  location     = var.location
  jurisdiction = var.jurisdiction
}

resource "cloudflare_r2_bucket_lock" "this" {
  count       = var.lock_seconds == null ? 0 : 1
  account_id  = cloudflare_r2_bucket.this.account_id
  bucket_name = cloudflare_r2_bucket.this.name
  jurisdiction = cloudflare_r2_bucket.this.jurisdiction
  rules = [{
    id      = "Lock ${var.lock_prefix}* of ${cloudflare_r2_bucket.this.name} for ${var.lock_seconds} seconds"
    enabled = true
    prefix  = var.lock_prefix
    condition = {
      type            = "Age"
      max_age_seconds = var.lock_seconds
    }
  }]
}