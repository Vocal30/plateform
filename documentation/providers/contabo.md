# Contabo

One command per need, to fill the `.tf`. Prices on https://contabo.com/en/vps/ (no public API for plans).

API : https://api.contabo.com

## API keys

Customer area → *API*: client ID, client secret, API user (email), API password.

```sh
# client id (console)
security add-generic-password -a "$USER" -s contabo-client-id -w
# client secret (console)
security add-generic-password -a "$USER" -s contabo-client-secret -w
# email (account)
security add-generic-password -a "$USER" -s contabo-api-user -w
# password (account)
security add-generic-password -a "$USER" -s contabo-api-password -w
```

`.envrc` (repository root) exports them for OpenTofu; `source ~/Documents/GitHub/Vocal30/plateform/.envrc` before tofu:

```sh
export CNTB_OAUTH2_CLIENT_ID=$(security find-generic-password -s contabo-client-id -w)
export CNTB_OAUTH2_CLIENT_SECRET=$(security find-generic-password -s contabo-client-secret -w)
export CNTB_OAUTH2_USER=$(security find-generic-password -s contabo-api-user -w)
export CNTB_OAUTH2_PASS=$(security find-generic-password -s contabo-api-password -w)
```

## Token (for curl)

```sh
# exchange the 4 keys for a token (valid a few minutes)
TOKEN=$(curl -s https://auth.contabo.com/auth/realms/contabo/protocol/openid-connect/token \
  -d client_id="$(security find-generic-password -s contabo-client-id -w)" \
  -d client_secret="$(security find-generic-password -s contabo-client-secret -w)" \
  --data-urlencode username="$(security find-generic-password -s contabo-api-user -w)" \
  --data-urlencode password="$(security find-generic-password -s contabo-api-password -w)" \
  -d grant_type=password | jq -r .access_token)
```

## Pick the plan (product_id)

No API: docs https://api.contabo.com/#tag/Instances/operation/createInstance → `productId` field (list of `V…` codes with their plan).

## Pick the region (region)

Same page, `region` field: `EU`, `US-central`, `US-east`, `US-west`, `SIN`, `UK`, `AUS`, `JPN`, `IND`.

## Pick the OS (image_id)

```sh
# standard Debian images: imageId + name
curl -s "https://api.contabo.com/v1/compute/images?standardImage=true&size=100" -H "Authorization: Bearer $TOKEN" -H "x-request-id: $(uuidgen)" | jq -r '.data[] | select(.name|test("debian";"i")) | "\(.imageId)\t\(.name)"'
```

## SSH key (ssh_keys)

Contabo needs the key registered first (a "secret"), then its id in the instance. The module does it with `~/.ssh/id_ed25519.pub`; nothing to do in the console.

```sh
# already registered keys: secretId + name
curl -s "https://api.contabo.com/v1/secrets?type=ssh" -H "Authorization: Bearer $TOKEN" -H "x-request-id: $(uuidgen)" | jq -r '.data[] | "\(.secretId)\t\(.name)"'
```

Machine created without a key: user `admin`, password received by email.

```sh
# install the key (asks for the password once)
ssh-copy-id -i ~/.ssh/id_ed25519.pub admin@<ip>
```

## Result in the .tf

```hcl
resource "contabo_secret" "ssh" {
  name  = "node-4"
  type  = "ssh"
  value = file(pathexpand("~/.ssh/id_ed25519.pub"))
}

resource "contabo_instance" "this" {
  display_name = "node-4"
  product_id   = "V91"          # plan (createInstance docs)
  region       = "EU"
  image_id     = "<imageId>"    # images command
  period       = 1              # commitment in months: 1, 3, 6, 12
  default_user = "admin"        # sudo, not root
  ssh_keys     = [tonumber(contabo_secret.ssh.id)]
}
```

Fields reference: https://search.opentofu.org/provider/contabo/contabo

## Good to know

- Changing `ssh_keys` or `image_id` reinstalls the server: the module ignores them after creation.
- `period` = commitment, price per duration on the website.
- Login as `admin` (sudo).
