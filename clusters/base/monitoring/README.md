# monitoring (base)

Prometheus, Alertmanager and Grafana (kube-prometheus-stack), Loki, Tempo, OpenTelemetry operator. Works alone with the chart defaults: Grafana login `admin` / `prom-operator`, reachable by port-forward only.

## Use it in a cluster

`clusters/<cluster>/monitoring.yaml`, the Flux Kustomization:

```yaml
apiVersion: kustomize.toolkit.fluxcd.io/v1
kind: Kustomization
metadata:
  name: monitoring
  namespace: flux-system
spec:
  dependsOn:
    - name: infra-controllers # StorageClass, cert-manager
  interval: 1h
  path: ./clusters/<cluster>/monitoring
  prune: true
  wait: true
  sourceRef:
    kind: GitRepository
    name: flux-system
```

`clusters/<cluster>/monitoring/kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base/monitoring
components: [] # options from clusters/components/monitoring/, each README says what to add
```
