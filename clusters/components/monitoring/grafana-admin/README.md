# grafana-admin

Grafana reads its admin login from the Secret `grafana-admin` instead of the chart default (`admin` / `prom-operator`).

## Needs

`clusters/<cluster>/monitoring/grafana-admin.sops.yaml`: Secret `grafana-admin` in namespace `monitoring`, keys `admin-user` and `admin-password` (how: `documentation/example-secret.md`).

`clusters/<cluster>/monitoring.yaml`, add to the Kustomization `monitoring`:

```yaml
spec:
  decryption:
    provider: sops # decrypt *.sops.yaml files before applying them
    secretRef:
      name: sops-age # the private key, in flux-system
```

## Enable

`clusters/<cluster>/monitoring/kustomization.yaml`, add:

```yaml
resources:
  - grafana-admin.sops.yaml
components:
  - ../../components/monitoring/grafana-admin
```

## Good to know

Grafana keeps its password in its database after the first start: a later change needs a reset (`documentation/services/grafana.md`).
