# grafana-ingress

Grafana on `https://grafana.<cluster_domain>`, certificate from Let's Encrypt (ClusterIssuer `cluster_issuer`, default `letsencrypt`).

## Needs

DNS: `grafana.<cluster_domain>` points to the nodes (the wildcard `*.<cluster_domain>` is enough).

`clusters/<cluster>/monitoring.yaml`, add to the Kustomization `monitoring`:

```yaml
spec:
  postBuild:
    substitute:
      cluster_domain: plateform.vocal30.com # replaces ${cluster_domain} in the files
      cluster_issuer: letsencrypt-dns # optional, default letsencrypt (HTTP-01)
```

## Enable

`clusters/<cluster>/monitoring/kustomization.yaml`, add:

```yaml
components:
  - ../../components/monitoring/grafana-ingress
```

## Check

```sh
# in plateform/: build as Flux would, variables replaced, nothing sent to the cluster; show the 3 lines after "hosts:"
flux build kustomization monitoring --path clusters/prod/monitoring --kustomization-file clusters/prod/monitoring.yaml --dry-run | grep -A3 "hosts:"
```
