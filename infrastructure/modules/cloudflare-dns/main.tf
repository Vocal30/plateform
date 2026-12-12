data "cloudflare_zone" "this" {
  filter = { name = var.zone }
}

resource "cloudflare_dns_record" "this" {
  for_each = toset(var.ips)
  zone_id  = data.cloudflare_zone.this.id
  name     = var.name
  type     = "A"
  content  = each.value
  ttl      = 60 # short: a dead node leaves the rotation fast
  proxied  = var.proxied
}
