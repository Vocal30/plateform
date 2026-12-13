variable "account_id" { type = string } # Cloudflare dashboard → right column of any page
variable "name" { type = string }       # bucket name: plateform-backups
variable "location" {
  type    = string
  default = "weur" # Western Europe
}
