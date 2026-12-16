variable "account_id" { type = string } # Cloudflare dashboard → right column of any page
variable "name" { type = string }       # bucket name: plateform-backups
variable "location" {
  type    = string
  default = "weur" # Western Europe
}

variable "jurisdiction" {
  type    = string
  default = "eu"
}

variable "lock_seconds" {
  description = "Objects can't be deleted before this many seconds (null = no lock)"
  type        = number
  default     = null
}

variable "lock_prefix" {
  description = "Only objects under this prefix are locked (empty = the whole bucket)"
  type        = string
  default     = ""
}
