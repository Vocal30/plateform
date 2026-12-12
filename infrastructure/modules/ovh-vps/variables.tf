variable "name" { type = string }
variable "plan_code" {
  type    = string
  default = "vps-2027-model2" # default value, like in a values.yaml
}
variable "datacenter" {
  type    = string
  default = "GRA"
}
variable "os" {
  type    = string
  default = "Debian 13"
}
variable "image_id" {
  type = string # Debian 13 id (documentation/providers/ovh.md, "Find the image id")
  default = "56725fe3-0c98-4628-aa55-e87a78ff7ddd"
}
variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub" # public key path, read by file()
}
