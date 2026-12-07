module "node_1" {
  source = "../modules/ovh-vps"
  name   = "node-1"
  datacenter = "SGP"
}