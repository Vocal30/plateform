# Ansible reads these hosts from the Tofu state (cloud.terraform.terraform_provider plugin)
resource "ansible_host" "control_plane" {
  for_each = local.control_planes
  name     = each.key
  groups   = ["control_plane"]
  variables = {
    ansible_host = each.value
    schedulable  = "true"
  }
}

resource "ansible_host" "worker" {
  for_each  = local.workers
  name      = each.key
  groups    = ["workers"]
  variables = { ansible_host = each.value }
}
