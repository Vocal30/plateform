# audit-log

The node collectors read the API audit log and send it to Loki, as `{service_name="kube-apiserver-audit"}`.

## Needs

The API servers write the log: Ansible role `audit-log` + audit options in `ansible/roles/control-plane/templates/kubeadm-config.yaml.j2`.

## Enable

`clusters/<cluster>/monitoring-configs/kustomization.yaml`, add:

```yaml
components:
  - ../../components/monitoring/audit-log
```
