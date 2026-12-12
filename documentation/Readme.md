# Plateform

A Kubernetes cluster in three steps, each in its own folder. Follow them in order.

Before:

- Providers: [OVH](./providers/ovh.md) · [Contabo](./providers/contabo.md) · [Cloudflare](./providers/cloudflare.md)
- Secrets, from the Keychain (`source .envrc`) or [Infisical](./infisical.md) (`infisical run`): provider keys and GitHub token
- [SOPS key](./secrets.md), once: Ansible gives it to Flux, so it must exist before step 2

1. [Machines](./infra.md) — OpenTofu orders the VPS (`infrastructure/`)
2. [Kubernetes](./ansible.md) — Ansible installs the cluster, the network and Flux (`ansible/`)
3. [Services](./flux.md) — Flux installs the rest from Git (`clusters/`)
