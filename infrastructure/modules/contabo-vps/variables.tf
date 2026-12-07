variable "name" { type = string }
variable "product_id" {
  type = string # plan, e.g. V91 (createInstance docs)
}
variable "region" {
  type    = string
  default = "EU"
}
variable "image_id" {
  type = string # Debian imageId (images command in the docs)
}
variable "period" {
  type    = number
  default = 1 # commitment in months: 1, 3, 6 or 12
}
variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub" # public key path, read by file()
}
