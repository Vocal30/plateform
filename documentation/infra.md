# 1. Machines (OpenTofu)

```sh
# install OpenTofu
brew install opentofu
```

## Order a node

One node = one `module` block in `infrastructure/prod/main.tf`. Values (plan, datacenter, options): see the [provider](./providers/ovh.md) docs.

```hcl
module "node_2" {
  source     = "../modules/ovh-vps"
  name       = "node-2"
  datacenter = "SGP"
}
```

The module sets the SSH key `~/.ssh/id_ed25519.pub` by default.

```sh
# in infrastructure/prod: load the provider keys from the Keychain (once per terminal),
# or prefix each command with your secrets manager, see infisical.md
source ../../.envrc
# download the providers (once, or after a version change)
tofu init
# what will change, without ordering anything
tofu plan
# order (paid)
tofu apply
# node hostnames, for the Ansible inventory
tofu output
```

Remove a node: delete its block, then `tofu apply`.

## Forgotten SSH key

Modules set `~/.ssh/id_ed25519.pub` at creation. Machine created without a key: see the "SSH key" section of the [provider](./providers/ovh.md).

Next: [2. Kubernetes](./ansible.md)
