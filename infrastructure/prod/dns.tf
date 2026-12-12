# Kubernetes API name, round-robin on the control planes
module "dns_k8s" {
  source = "../modules/cloudflare-dns"
  zone   = "vocal30.com"
  name   = "k8s.plateform.vocal30.com"
  ips    = values(local.control_planes)
}

# Traefik entry: the platform itself, on every node (Traefik runs on all of them)
module "dns_plateform" {
  source = "../modules/cloudflare-dns"
  zone   = "vocal30.com"
  name   = "plateform.vocal30.com"
  ips    = concat(values(local.control_planes), values(local.workers))
}

# Every service: <anything>.plateform.vocal30.com, no record to add per service
module "dns_plateform_wildcard" {
  source = "../modules/cloudflare-dns"
  zone   = "vocal30.com"
  name   = "*.plateform.vocal30.com"
  ips    = concat(values(local.control_planes), values(local.workers))
}
