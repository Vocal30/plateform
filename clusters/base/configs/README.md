# configs (base)

What needs the CRDs of `controllers/`: the ClusterIssuer `letsencrypt-http` (Let's Encrypt, HTTP-01 through Traefik). Works alone: any Ingress with `cert-manager.io/cluster-issuer: letsencrypt-http` gets a certificate.

## Use it in a cluster

`clusters/<cluster>/infrastructure.yaml`, the Flux Kustomization `infra-configs`:

```yaml
apiVersion: kustomize.toolkit.fluxcd.io/v1
kind: Kustomization
metadata:
  name: infra-configs
  namespace: flux-system
spec:
  dependsOn:
    - name: infra-controllers # the CRDs come from the charts
  interval: 1h
  path: ./clusters/<cluster>/configs
  prune: true
  sourceRef:
    kind: GitRepository
    name: flux-system
```

`clusters/<cluster>/configs/kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base/configs
components: [] # options from clusters/components/configs/, each README says what to add
```
