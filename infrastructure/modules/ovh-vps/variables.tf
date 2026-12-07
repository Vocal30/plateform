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
variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub" # public key path, read by file()
}
