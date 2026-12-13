# letsencrypt-dns-cloudflare

A second ClusterIssuer, `letsencrypt-dns`: Let's Encrypt checks the domain with a Cloudflare TXT record (DNS-01) instead of `http://…/.well-known` (HTTP-01). No port 80 needed, wildcard certificates possible. The base issuer `letsencrypt` (HTTP-01) stays.

## Needs

Cloudflare token: My Profile → API Tokens → template "Edit zone DNS", Zone → DNS → Edit and Zone → Zone → Read, on your zone only.

`clusters/<cluster>/configs/cloudflare-api-token.sops.yaml`: Secret `cloudflare-api-token` in namespace `cert-manager`, key `api-token` (how: `documentation/example-secret.md`).

`clusters/<cluster>/infrastructure.yaml`, add to the Kustomization `infra-configs`:

```yaml
spec:
  path: ./clusters/<cluster>/configs
  decryption:
    provider: sops # decrypt *.sops.yaml files before applying them
    secretRef:
      name: sops-age # the private key, in flux-system
```

## Enable

`clusters/<cluster>/configs/kustomization.yaml`, add:

```yaml
resources:
  - cloudflare-api-token.sops.yaml
components:
  - ../../components/configs/letsencrypt-dns-cloudflare
```

An Ingress uses it with the annotation `cert-manager.io/cluster-issuer: letsencrypt-dns`.

## Check

```sh
# READY True = the Let's Encrypt account is registered
kubectl get clusterissuers
```
