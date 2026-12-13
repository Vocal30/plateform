# Secrets encrypted in etcd

Kubernetes stores Secrets in etcd, on the control planes' disks and in every etcd snapshot. Without encryption they are only base64: whoever gets a disk or a snapshot reads every password. With it, the API server encrypts each Secret (secretbox) before writing it; `kubectl get secret` still shows it to whoever has the rights. It does not protect from someone root on a control plane: the key is on the same disk.

## Key (once)

```sh
# in plateform/: 32 random bytes, straight into Infisical, never on screen
infisical secrets set ETCD_ENCRYPTION_KEY="$(openssl rand -base64 32)" --env=prod > /dev/null
```

- `openssl rand -base64 32`: 32 random bytes as text, the size secretbox needs.
- `> /dev/null`: `infisical secrets set` shows the value it saved; this hides it.

`site.yml` (role `etcd-encryption`) does the rest: key file on each control plane before `kubeadm init`, kubeadm points the API server to it. The cluster is encrypted from its first Secret.

## Check

```sh
# read a Secret straight from etcd: must start with k8s:enc:secretbox:v1:key1
kubectl -n kube-system exec etcd-node-1 -- etcdctl --cacert /etc/kubernetes/pki/etcd/ca.crt --cert /etc/kubernetes/pki/etcd/server.crt --key /etc/kubernetes/pki/etcd/server.key get /registry/secrets/monitoring/grafana-admin --print-value-only | head -c 40
```

## Good to know

- Losing the key = losing every Secret stored in etcd. It lives in Infisical; the SOPS files in Git recreate the Secrets anyway.
- Changing the key: add the new one first in the list, restart the API servers, rewrite the Secrets, then remove the old one.
