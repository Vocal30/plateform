data "ovh_me" "account" {}

resource "ovh_vps" "this" {
  display_name   = var.name
  ovh_subsidiary = data.ovh_me.account.ovh_subsidiary
  public_ssh_key = file(pathexpand(var.ssh_public_key))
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
    ignore_changes = [plan, plan_option, public_ssh_key] # key set at creation only
    #prevent_destroy = true
  }
}