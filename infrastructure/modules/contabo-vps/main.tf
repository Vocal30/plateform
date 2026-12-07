# Contabo needs the key registered first (a "secret"), then its id in the instance
resource "contabo_secret" "ssh" {
  name  = var.name
  type  = "ssh"
  value = file(pathexpand(var.ssh_public_key))
}

resource "contabo_instance" "this" {
  display_name = var.name
  product_id   = var.product_id
  region       = var.region
  image_id     = var.image_id
  period       = var.period
  default_user = "admin" # sudo, not root
  ssh_keys     = [tonumber(contabo_secret.ssh.id)]

  lifecycle {
    ignore_changes = [ssh_keys, image_id] # changing them reinstalls the server
  }
}
