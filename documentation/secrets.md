# Secrets in Git (SOPS)

Cluster secrets (Grafana password, S3 keys…) live in Git, encrypted with SOPS. Flux decrypts them in the cluster: a rebuilt cluster gets its apps and their passwords back. The age private key `SOPS_AGE_KEY` lives in Infisical (`prod`), never in Git.

## Key (once)

```sh
# in plateform/: create the age key and store it in Infisical; it goes straight from age-keygen to Infisical, never on screen
infisical secrets set SOPS_AGE_KEY="$(age-keygen | grep AGE-SECRET-KEY)" --env=prod > /dev/null
```

- `age-keygen`: makes a new key pair.
- `grep AGE-SECRET-KEY`: keeps only the private key line.
- `> /dev/null`: `infisical secrets set` shows the value it saved; this hides it.

Ansible (role `flux`) copies it into the cluster, Secret `sops-age` in `flux-system`, before installing Flux: run it through `infisical run`.

## SOPS

`.sops.yaml`, at the root of `plateform/`, tells SOPS which files to encrypt, which fields, and with which public key.

```sh
# in plateform/: write .sops.yaml, with the public key computed from the private key in Infisical
cat > .sops.yaml <<EOF
creation_rules:
  - path_regex: .*\.sops\.yaml$
    encrypted_regex: ^(data|stringData)$
    age: $(infisical run --silent --env=prod -- sh -c 'echo "$SOPS_AGE_KEY" | age-keygen -y')
EOF
```

- `path_regex`: only files named `*.sops.yaml` are encrypted.
- `encrypted_regex`: only `data` and `stringData`; the Secret's name and namespace stay readable.
- `age`: the public key (`age1pq1…`, post-quantum, age ≥ 1.4); `age-keygen -y` derives it from the private key.
- `--silent`: keeps Infisical's messages (update notice) out of the file.
