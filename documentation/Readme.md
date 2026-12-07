# Plateform

A Kubernetes cluster in three steps, each in its own folder. Follow them in order.

Before: secrets, from the Keychain (`source .envrc`) or [Infisical](./infisical.md) (`infisical run`): provider keys and GitHub token

1. [Machines](./infra.md) — OpenTofu orders the VPS (`infrastructure/`)
2. [Kubernetes](./ansible.md) — Ansible installs the cluster and the network (`ansible/`)
3. [Services](./flux.md) — Flux installs the rest from Git (`clusters/`)

Providers: [OVH](./providers/ovh.md) · [Contabo](./providers/contabo.md)
