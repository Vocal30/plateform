data "ovh_me" "account" {}

resource "ovh_vps" "this" {
  display_name   = var.name
  ovh_subsidiary = data.ovh_me.account.ovh_subsidiary
  public_ssh_key = file(pathexpand(var.ssh_public_key))
  image_id       = var.image_id # reinstalled after delivery: the only way to set the key
  plan = [{
    plan_code    = var.plan_code
    duration     = "P1M"
    pricing_mode = "default"
    configuration = [
      { label = "vps_datacenter", value = var.datacenter },
      { label = "vps_os", value = var.os },
    ]
  }]

  plan_option = [
    {
      plan_code    = "option-auto-backup-2027-1-model2"
      duration     = "P1M"
      pricing_mode = "default"
      quantity     = 1
    },
    {
      plan_code    = "option-storage-local-2027-model2"
      duration     = "P1M"
      pricing_mode = "default"
      quantity     = 1
    },
    { plan_code    = "option-linux"
      duration     = "P1M"
      pricing_mode = "default"
      quantity     = 1
    },
  ]

  lifecycle {
    ignore_changes = [ovh_subsidiary, plan, plan_option, public_ssh_key, image_id] # order fields, used at creation only
    #prevent_destroy = true
  }
}

# The VPS resource has no IP field: read it back from the API
data "ovh_vps" "this" {
  service_name = ovh_vps.this.service_name
}