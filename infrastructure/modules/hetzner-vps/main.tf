# Hetzner needs the key registered first, then its id in the server
resource "hcloud_ssh_key" "this" {
  name       = var.name
  public_key = file(pathexpand(var.ssh_public_key))
}

resource "hcloud_server" "this" {
  name        = var.name
  server_type = var.server_type
  location    = var.location
  image       = var.image
  ssh_keys    = [hcloud_ssh_key.this.id]
}
