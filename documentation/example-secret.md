# Example: a secret for one app

## Add a secret

A secret belongs to one cluster: `clusters/prod/<app>/<name>.sops.yaml`, listed in `clusters/prod/<app>/kustomization.yaml`. `clusters/base/` keeps the chart defaults and never holds a secret. The Flux Kustomization of `<app>` needs `decryption` (see `clusters/prod/monitoring.yaml`).

```sh
# in plateform/: a Secret with a random value, encrypted before it touches the disk
kubectl create secret generic <name> --namespace=<namespace> --from-literal=<key>="$(openssl rand -base64 24)" --dry-run=client -o yaml | sops -e --filename-override <name>.sops.yaml /dev/stdin > clusters/prod/<app>/<name>.sops.yaml
```

- `--dry-run=client -o yaml`: only prints the Secret, sends nothing to the cluster.
- `--filename-override`: the name SOPS matches against `.sops.yaml` (input comes from the pipe).

## Read a secret

```sh
# copy one value to the clipboard, never on screen
infisical run --silent --env=prod -- sops -d --extract '["data"]["<key>"]' clusters/prod/<app>/<name>.sops.yaml | base64 -d | pbcopy
```

- `infisical run`: gives `SOPS_AGE_KEY` to sops; without it, "Failed to get the data key".
- `base64 -d`: `kubectl create secret` stores `data` values in base64.

## Change a secret

```sh
# open the file decrypted in $EDITOR; saving re-encrypts it
infisical run --silent --env=prod -- sops edit clusters/prod/<app>/<name>.sops.yaml
```

Then commit and push: Flux updates the Secret. Never change a secret in an app's UI: Git is the source of truth.
