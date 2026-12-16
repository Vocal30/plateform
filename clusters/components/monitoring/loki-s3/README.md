# loki-s3

Loki stores its logs in an S3 bucket instead of the node's disk. The disk keeps only the last minutes (WAL) and a cache.

## Needs

`clusters/<cluster>/monitoring/loki-s3.sops.yaml`: Secret `loki-s3` in namespace `monitoring`, keys `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` (R2 keys from the Cloudflare token: [Longhorn](../../../../documentation/services/longhorn.md#backups-to-s3)).

`clusters/<cluster>/monitoring.yaml`, add to the Kustomization `monitoring`:

```yaml
spec:
  postBuild:
    substitute:
      loki_s3_bucket: plateform-logs
      loki_s3_endpoint: https://<account id>.eu.r2.cloudflarestorage.com
```

## Enable

`clusters/<cluster>/monitoring/kustomization.yaml`, add:

```yaml
resources:
  - loki-s3.sops.yaml
components:
  - ../../components/monitoring/loki-s3
```

## Good to know

Retention is 8 days: the bucket locks Loki's chunks (`fake/`) for 7, so the compactor never deletes a locked chunk.
