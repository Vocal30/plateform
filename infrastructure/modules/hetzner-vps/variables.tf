variable "name" { type = string }
variable "server_type" {
  type    = string
  default = "cx23"
}
variable "location" {
  type    = string
  default = "hel1"
}
variable "image" {
  type    = string
  default = "debian-13"
}
variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub" # public key path, read by file()
}
