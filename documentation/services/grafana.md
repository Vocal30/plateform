# Grafana

Login: user `admin`, password in `clusters/prod/monitoring/grafana-admin.sops.yaml` (read it: [Example secret](../example-secret.md)). Without this file, the chart default applies (`admin` / `prom-operator`).

```sh
# open Grafana on http://localhost:3000
kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80
```

## Reset the admin password

Grafana keeps its admin password in its own database after the first start: needed when the password changes in Git, or when Grafana ran before `grafana-admin.sops.yaml` existed.

```sh
# in plateform/: set Grafana's admin password to the value in Git
kubectl -n monitoring exec deploy/kube-prometheus-stack-grafana -c grafana -- grafana cli admin reset-admin-password "$(infisical run --silent --env=prod -- sops -d --extract '["data"]["admin-password"]' clusters/prod/monitoring/grafana-admin.sops.yaml | base64 -d)"
```

- `kubectl exec deploy/…`: runs a command inside the Grafana pod.
- `grafana cli admin reset-admin-password`: Grafana's own command to change the password in its database.
