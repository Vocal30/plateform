# 2. Kubernetes (Ansible)

Ansible installs only what Flux cannot: Kubernetes and the pod network (Cilium). Everything else goes through Flux ([step 3](./flux.md)).

```sh
# install Ansible
brew install ansible
# in ansible/: ufw, modprobe, sysctl, helm, taint modules
ansible-galaxy collection install -r requirements.yml
# Python library for the kubernetes.core modules, in Ansible's own Python (on the Mac only)
$(brew --prefix ansible)/libexec/bin/pip install kubernetes
```

## Declare the nodes

`ansible/inventories/prod/tofu.yml`: hosts read from the Tofu state (roles set in `infrastructure/prod/node.tf`). See them with `ansible-inventory --graph`.

```yaml
control_plane:
  hosts:
    node-1: { ansible_host: vps-xxxx.vps.ovh.net, schedulable: true }
    node-2: { ansible_host: vps-yyyy.vps.ovh.net, schedulable: false }
workers:
  hosts:
    node-3: { ansible_host: vps-zzzz.vps.ovh.net }
```

Three possible roles for a node:

- **control plane + pods** (`schedulable: true`): single node, or small cluster.
- **control plane only** (`schedulable: false`): the taint keeps pods off it.
- **worker** (`workers` group): runs pods only.

Switch a control plane: change `schedulable`, rerun the playbook.

Before a 2nd control plane: `control_plane_endpoint` in `group_vars/all.yml` must be a DNS name (`api.mydomain`) pointing to the control planes. It is fixed at cluster creation; with an IP, losing node-1 = losing the API.

Three control planes, not two: etcd needs a majority (2 out of 3) to work.

## Run

The playbook reads three keys from Infisical (`prod`): `GITHUB_TOKEN` (Flux bootstrap), `SOPS_AGE_KEY` (secrets in Git, [secrets.md](./secrets.md)), `ETCD_ENCRYPTION_KEY` (Secrets encrypted in etcd, [etcd-encryption.md](./etcd-encryption.md)).

```sh
# in ansible/: check Ansible reaches every node over SSH
ansible all -m ping
# the whole cluster; rerunnable, skips what is already done
infisical run --env=prod -- ansible-playbook site.yml
# only some roles (tags = role names: common, security, k8s, longhorn, etcd-encryption, control-plane, cilium, flux, join, taints)
infisical run --env=prod -- ansible-playbook site.yml --tags flux
```

- `-m ping`: test module, connects and checks Python.
- Add a node: a module and a line in `control_planes` or `workers` (`infrastructure/prod/node.tf`), `tofu apply`, then rerun the whole `site.yml` (no `--limit`: the other nodes must open their firewall to the new one).

## What site.yml does

1. All nodes: swap off, kernel modules, firewall (ufw, fail2ban), containerd, kubeadm/kubelet/kubectl, iSCSI for [Longhorn](./services/longhorn.md).
2. Control planes: etcd encryption key file.
3. First control plane: `kubeadm init`, kubeconfig copied to `ansible/output/prod.kubeconfig`, Cilium (WireGuard).
4. Other control planes then workers: `kubeadm join`, one at a time.
5. Taints according to `schedulable`.

## Use the cluster

```sh
# in ansible/: point kubectl, helm and flux at the cluster (this terminal only)
export KUBECONFIG=$PWD/output/prod.kubeconfig
# or for one command only
kubectl --kubeconfig output/prod.kubeconfig get nodes
# Ready nodes = cluster and network ok
kubectl get nodes -o wide
# Tab completion (once, in ~/.zshrc after compinit)
echo 'source <(kubectl completion zsh); source <(flux completion zsh); source <(helm completion zsh)' >> ~/.zshrc
```

## Good to know

- Upgrade Cilium: change `cilium_version` (`roles/cilium/defaults`), rerun.
- Upgrade Kubernetes: `k8s_version` (`roles/k8s/defaults`) changes the APT repository; the upgrade itself is done with `kubeadm upgrade`.
- Login as `debian`, `become` = sudo.

Next: [3. Services](./flux.md)
