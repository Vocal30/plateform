variable "zone" { type = string }      # vocal30.com
variable "name" { type = string }      # full name: k8s.plateform.vocal30.com
variable "ips" { type = list(string) } # one A record per IP (round-robin)
variable "proxied" {
  type    = bool
  default = false # DNS only: traffic goes straight to the nodes
}
