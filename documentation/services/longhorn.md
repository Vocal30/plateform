# Longhorn

Volumes for pods (Prometheus, Grafana, Loki, databases), each copied on 2 nodes: a node dies, the pod restarts elsewhere with its data. Replaces `local-path`, which keeps a volume on one node's disk. Optional: backups of every volume to an S3 bucket.

Pods in `longhorn-system`: `longhorn-manager` on every node, the CSI driver (Kubernetes asks it for volumes), a web UI.

## Nodes (Ansible)

Longhorn attaches its volumes to the node through iSCSI. The role `longhorn` (`ansible/roles/longhorn`, in the play "Prepare all nodes" of `site.yml`) installs `open-iscsi`, starts `iscsid`, loads the kernel module `iscsi_tcp`. For [encrypted volumes](#encrypted-volumes) it also installs `cryptsetup` (formats and opens LUKS volumes) and loads `dm_crypt` (the kernel's disk encryption).

```sh
# in ansible/: only this role, on every node
ansible-playbook site.yml --tags longhorn
# check: "active" and a count above 0 on every node
ansible all -b -m shell -a 'systemctl is-active iscsid; lsmod | grep -c iscsi_tcp'
# check: a cryptsetup version and a count above 0 on every node
ansible all -b -m shell -a 'cryptsetup --version; lsmod | grep -c dm_crypt'
```

## Install (Flux)

`clusters/base/controllers/longhorn/release.yaml`: namespace, Helm repository, HelmRelease. Applied by the Kustomization `infra-controllers` like every chart of `clusters/base/controllers/`.

- `defaultClassReplicaCount: 2`: copies of each volume.
- `defaultClass: false`: `local-path` stays the default StorageClass until the monitoring volumes move. A volume uses Longhorn with `storageClassName: longhorn`.

## Backups to S3

Component `clusters/components/configs/longhorn-backup-s3`: a `BackupTarget` (the bucket) and a `RecurringJob` `backup-nightly` (at 03:00, 7 backups kept), opt-in: only the volumes labeled `recurring-job-group.longhorn.io/backup=enabled`, to keep R2 inside its free 10 GB. Monitoring volumes are never backed up. Each backup sends only what changed since the last one.

The cluster gives two things.

### 1. The Secret with the bucket keys

Longhorn reads the S3 keys from the Secret `backup-s3` in `longhorn-system`, keys `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_ENDPOINTS` (the standard S3 names, any S3 provider).

For Cloudflare R2, the Cloudflare token in Infisical (`CLOUDFLARE_API_TOKEN`, permission Account → Workers R2 Storage → Edit) gives the keys:

- access key ID = the token's id (Cloudflare → My Profile → API Tokens → Edit: the id is in the page address);
- secret access key = SHA-256 of the token's value;
- endpoint = `https://<account id>.eu.r2.cloudflarestorage.com`, `.eu` for an EU bucket (`tofu output r2_backup_s3_endpoint`).

```sh
# in plateform/: Secret backup-s3, encrypted with SOPS, in prod's configs
infisical run --silent --env=prod --command 'kubectl create secret generic backup-s3 --namespace=longhorn-system --from-literal=AWS_ACCESS_KEY_ID=f04644654f522f317235b18dd2b6c6a1 --from-literal=AWS_SECRET_ACCESS_KEY="$(printf %s "$CLOUDFLARE_API_TOKEN" | shasum -a 256 | cut -d" " -f1)" --from-literal=AWS_ENDPOINTS=https://2a4ce92f7414a0b3f4577bece34c4b95.eu.r2.cloudflarestorage.com --dry-run=client -o yaml | sops -e --filename-override backup-s3.sops.yaml /dev/stdin > clusters/prod/configs/backup-s3.sops.yaml'
```

- `infisical run --command '…'`: runs the text in a shell after injecting the secrets, so `$CLOUDFLARE_API_TOKEN` is read there, not by your terminal (where it is empty).
- `--from-literal=NAME=value`: one key of the Secret.
- `printf %s "$CLOUDFLARE_API_TOKEN"`: the token, without a newline (a newline changes the hash).
- `| shasum -a 256`: its SHA-256 hash.
- `| cut -d" " -f1`: keeps the hash only, `shasum` adds ` -` after it.
- `--dry-run=client -o yaml`: writes the Secret as YAML, sends nothing to the cluster.
- `sops -e --filename-override backup-s3.sops.yaml /dev/stdin`: encrypts the piped text with the rules of `.sops.yaml`.

Then list it in `clusters/prod/configs/kustomization.yaml` (`resources: - backup-s3.sops.yaml`).

### 2. The bucket address

`clusters/prod/infrastructure.yaml`, Kustomization `infra-configs`:

```yaml
spec:
  postBuild:
    substitute:
      longhorn_backup_target: s3://plateform-backups@auto/longhorn # bucket@region/folder, R2 region = auto
```

And the component in `clusters/prod/configs/kustomization.yaml` (`components: - ../../components/configs/longhorn-backup-s3`).

## Encrypted volumes

Longhorn encrypts a volume with LUKS when its StorageClass says `encrypted: "true"`: the app writes in clear, the disk and the S3 backups hold encrypted data only. Longhorn opens the volume with a key read from a Secret.

### 1. The key, in Infisical

```sh
# in plateform/: 32 random bytes, stored as LONGHORN_CRYPTO_KEY in prod
infisical secrets set LONGHORN_CRYPTO_KEY="$(openssl rand -base64 32)" --env=prod > /dev/null
```

- `openssl rand -base64 32`: 32 random bytes (256 bits), written as text.
- `--env=prod`: the Infisical environment.
- `> /dev/null`: Infisical prints the value back in a table, this hides it.

Losing this key makes every encrypted volume and its backups unreadable. Never change it while volumes use it.

### 2. The Secret with the key

Longhorn reads the Secret `longhorn-crypto` in `longhorn-system`, keys from the [Longhorn guide](https://longhorn.io/docs/1.13.0/advanced-resources/security/volume-encryption/).

```sh
# in plateform/: Secret longhorn-crypto, encrypted with SOPS, in prod's configs
infisical run --silent --env=prod --command 'kubectl create secret generic longhorn-crypto --namespace=longhorn-system --from-literal=CRYPTO_KEY_VALUE="$LONGHORN_CRYPTO_KEY" --from-literal=CRYPTO_KEY_PROVIDER=secret --from-literal=CRYPTO_KEY_CIPHER=aes-xts-plain64 --from-literal=CRYPTO_KEY_HASH=sha256 --from-literal=CRYPTO_KEY_SIZE=256 --from-literal=CRYPTO_PBKDF=argon2i --dry-run=client -o yaml | sops -e --filename-override longhorn-crypto.sops.yaml /dev/stdin > clusters/prod/configs/longhorn-crypto.sops.yaml'
```

- `CRYPTO_KEY_VALUE`: the key, read from Infisical inside `infisical run`.
- `CRYPTO_KEY_PROVIDER=secret`: the key is in this Secret.
- `CRYPTO_KEY_CIPHER=aes-xts-plain64`, `CRYPTO_KEY_SIZE=256`: AES, the LUKS default.
- `CRYPTO_KEY_HASH=sha256`, `CRYPTO_PBKDF=argon2i`: how LUKS turns the key into the disk key.
- the other options: see [Backups to S3](#1-the-secret-with-the-bucket-keys).

Then list it in `clusters/prod/configs/kustomization.yaml` (`resources: - longhorn-crypto.sops.yaml`).

## Check

```sh
# Longhorn running: every pod Running
kubectl -n longhorn-system get pods
# the StorageClass longhorn exists
kubectl get storageclass
# AVAILABLE true = Longhorn reaches the bucket with the keys
kubectl -n longhorn-system get backuptargets
# backups made by the nightly job
kubectl -n longhorn-system get backups
```
