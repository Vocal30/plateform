# Roles: the single place that decides who is control plane or worker.
# DNS (dns.tf) and the Ansible inventory (inventory.tf) are built from these.
locals {
  control_planes = {
    "node-1" = module.node_1.ip
    "node-2" = module.node_2.ip
    "node-3" = module.node_3.ip
  }
  workers = {
    "node-4" = module.node_4.ip
  }
}

module "node_1" {
  source = "../modules/ovh-vps"
  name   = "node-1"
  datacenter = "SGP"
  image_id = "56725fe3-0c98-4628-aa55-e87a78ff7ddd" # Debian 13
}

module "node_2" {
  source = "../modules/ovh-vps"
  name   = "node-2"
  datacenter = "SGP"
  image_id = "56725fe3-0c98-4628-aa55-e87a78ff7ddd" # Debian 13
}

module "node_3" {
  source = "../modules/contabo-vps"
  name   = "node-3"
  region = "SIN"
  product_id = "V153"
  image_id = "0a3f4b06-a104-4917-bc85-11eba40cb6de"
}

module "node_4" {
  source = "../modules/contabo-vps"
  name   = "node-4"
  region = "SIN"
  product_id = "V153"
  image_id = "0a3f4b06-a104-4917-bc85-11eba40cb6de"
}
