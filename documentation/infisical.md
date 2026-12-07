# Secrets (Infisical)

Provider keys and the GitHub token live in Infisical (cloud), project `plateform`, environment `prod`. `infisical run` injects them as environment variables: tofu, ansible and flux read them as if exported. `.envrc` (Keychain) still works as a fallback.

## Install (once per machine)

```sh
# Infisical CLI
brew install infisical/get-cli/infisical
# log in with your account (opens the browser)
infisical login
# in plateform/: link the folder to the project (writes .infisical.json, no secret inside)
infisical init
```

## Secrets to create

Name = the environment variable the tools expect.

- `OVH_APPLICATION_KEY`, `OVH_APPLICATION_SECRET`, `OVH_CONSUMER_KEY`
- `CNTB_OAUTH2_CLIENT_ID`, `CNTB_OAUTH2_CLIENT_SECRET`, `CNTB_OAUTH2_USER`, `CNTB_OAUTH2_PASS`
- `GITHUB_TOKEN`

```sh
# copy the Keychain secrets to paste them in Infisical (nothing written to disk)
source .envrc && env | grep -E '^(OVH_|CNTB_|GITHUB_TOKEN)' | pbcopy
# empty the clipboard after the import
pbcopy < /dev/null
```

## Use

```sh
# order the machines
infisical run --env=prod -- tofu apply
# install the cluster and Flux
infisical run --env=prod -- ansible-playbook site.yml
```

## GitHub CI access

A machine identity with Universal Auth (free tier, no OIDC). Account region: EU (`eu.infisical.com`).

1. Organization → Access Control → Machine Identities → Create: name `github-ci`, role `No Access` (Universal Auth is added by default).
2. In `github-ci` → Add to Product: Secrets Management, project `plateform`, role `Viewer`.
3. In `github-ci` → Universal Auth → create a client secret (shown once). Copy it with the client ID.
4. GitHub repository → Settings → Secrets and variables → Actions: `INFISICAL_CLIENT_ID`, `INFISICAL_CLIENT_SECRET`.
5. Project slug: project Settings in Infisical (may have a suffix).

```yaml
- uses: Infisical/secrets-action@v1
  with:
    method: universal
    domain: https://eu.infisical.com
    client-id: ${{ secrets.INFISICAL_CLIENT_ID }}
    client-secret: ${{ secrets.INFISICAL_CLIENT_SECRET }}
    project-slug: plateform
    env-slug: prod
# next steps see the secrets as environment variables
```

## Good to know

- The client secret is the only secret stored in GitHub: read-only on this project, revocable in Infisical.
- `infisical login` asks the region: choose EU.
- Infisical stays in the cloud: the cluster must not depend on itself to be rebuilt.
