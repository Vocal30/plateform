# longhorn-backup-s3

Longhorn backups to an S3 bucket: the `BackupTarget` points Longhorn to the bucket, the `RecurringJob` `backup-nightly` backs up, at 03:00, only the volumes labeled `recurring-job-group.longhorn.io/backup=enabled` (opt-in) and keeps 7 backups per volume. Each backup sends only what changed since the last one. Without this component, Longhorn still replicates volumes across nodes, with no copy outside the cluster.

## Needs

`clusters/<cluster>/configs/backup-s3.sops.yaml`: Secret `backup-s3` in namespace `longhorn-system`, keys `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_ENDPOINTS` (how, R2 keys from the Cloudflare token: [Longhorn](../../../../documentation/services/longhorn.md#backups-to-s3)).

`clusters/<cluster>/infrastructure.yaml`, add to the Kustomization `infra-configs` (with `decryption`, see `letsencrypt-dns-cloudflare`):

```yaml
spec:
  postBuild:
    substitute:
      longhorn_backup_target: s3://<bucket>@<region>/longhorn # R2 region = auto
```

## Enable

`clusters/<cluster>/configs/kustomization.yaml`, add:

```yaml
resources:
  - backup-s3.sops.yaml
components:
  - ../../components/configs/longhorn-backup-s3
```

## Check

```sh
# AVAILABLE true = Longhorn reaches the bucket with the keys
kubectl -n longhorn-system get backuptargets
# backups made by the nightly job
kubectl -n longhorn-system get backups
```
