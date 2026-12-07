# 3. Services (Flux)

Flux reads the Git repository and applies what it contains. Add a service = add a file, commit, push. No more manual `helm install`.

- `clusters/prod/`: what Flux reads for this cluster (`flux-system/` created by the bootstrap, `infrastructure.yaml`).
- `clusters/base/controllers/`: one folder per Helm chart (cert-manager, traefik, metrics-server).
- `clusters/base/configs/`: what needs the charts' CRDs (ClusterIssuer), applied after.

## Install Flux

`ansible-playbook site.yml` runs the bootstrap (role `flux`, from the Mac). It needs the Flux CLI and `GITHUB_TOKEN` in the shell.

```sh
# Flux CLI
brew install fluxcd/tap/flux
# GitHub token (repo rights) so Flux can push its config and read the repository
source .envrc
# by hand only if needed: install Flux in the cluster and plug it to clusters/prod
flux bootstrap github --owner=Vocal30 --repository=plateform --branch=main --path=clusters/prod --personal=false
```

- `--path`: folder Flux reads for this cluster; another cluster = another folder.
- `--personal=false`: the repository belongs to the Vocal30 organization.
- The bootstrap commits `clusters/prod/flux-system/`: run `git pull` afterwards.
- Repository, branch and owner: `ansible/inventories/prod/group_vars/all.yml`.

## Add a chart

A folder `clusters/base/controllers/<app>/` with `kustomization.yaml` and `release.yaml` (Namespace, HelmRepository, HelmRelease), then a line in `clusters/base/controllers/kustomization.yaml`.

```sh
# find the chart name and its versions
helm search repo <repo>/<chart> --versions | head
# chart's possible values, for the values: section
helm show values <repo>/<chart>
# check the files before pushing
kubectl kustomize clusters/base/controllers
```

`version: "1.20.x"` follows patches; change the number to upgrade.

## Monitor

```sh
# Kustomizations status (Ready = applied)
flux get kustomizations
# charts status
flux get helmreleases -A
# apply now, without waiting for the interval
flux reconcile kustomization flux-system --with-source
# why it is stuck
flux logs --level=error
```

## Good to know

- Delete a folder + push = uninstall (`prune: true`).
- Cilium stays in Ansible: without a network, Flux itself does not start.
- The Let's Encrypt email is in `clusters/base/configs/cluster-issuer.yaml`.
