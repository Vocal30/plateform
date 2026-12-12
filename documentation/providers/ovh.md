# OVH

One command per need, to fill the `.tf`. Catalog and stock are public, no key needed.

Catalog: https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR (prices excl. VAT, `/1e8` → €)

## API keys

Created at https://eu.api.ovh.com/createToken/ (`GET POST PUT DELETE` rights on `/*`), stored in the macOS Keychain.

```sh
# store the 3 keys (once)
security add-generic-password -a "$USER" -s ovh-app-key -w
security add-generic-password -a "$USER" -s ovh-app-secret -w
security add-generic-password -a "$USER" -s ovh-consumer-key -w
```

`.envrc` (repository root) exports them for OpenTofu:

```sh
export OVH_APPLICATION_KEY=$(security find-generic-password -s ovh-app-key -w)
export OVH_APPLICATION_SECRET=$(security find-generic-password -s ovh-app-secret -w)
export OVH_CONSUMER_KEY=$(security find-generic-password -s ovh-consumer-key -w)
```

```sh
# load the keys in the terminal, before tofu (once per terminal)
source ~/Documents/GitHub/Vocal30/plateform/.envrc
```

## Pick the plan (plan_code)

```sh
# 2027 plan codes (vps-2027-model1 … model4)
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq -r '.plans[].planCode' | grep 2027

# search any code, plan or option, by pattern (backup, storage, disk, snapshot…)
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq -r '.plans[], .addons[] | select(.planCode|test("backup")) | "\(.planCode)\t\(.invoiceName)"'
```

## Pick the price (pricing_mode)

```sh
# monthly prices of a plan or option, per mode (default, upfront6, upfront12)
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq -c '.plans[], .addons[] | select(.planCode=="vps-2027-model2") | .pricings[] | select(.interval==1) | {mode, commitment, price:(.price/1e8)}'
```

## Pick datacenter and OS (configuration)

```sh
# possible values of vps_datacenter / vps_os
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq '.plans[] | select(.planCode=="vps-2027-model2") | .configurations'

# datacenter code → city, country (GRA → Gravelines, France…)
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq -r '[.products[].blobs.meta.configurations[]? | select(.name=="vps_datacenter") | .values[] | "\(.value)\t\(.blobs.technical.datacenter.city), \(.blobs.technical.datacenter.country)"] | unique[]'

# datacenters where the plan is in stock now (Linux)
curl -s "https://eu.api.ovh.com/v1/vps/order/rule/datacenter?ovhSubsidiary=FR&planCode=vps-2027-model2" | jq -r '.datacenters[] | select(.linuxStatus=="available") | .datacenter'
```

## Pick the options (plan_option)

```sh
# option families: mandatory = one option required in plan_option
curl -s "https://eu.api.ovh.com/v1/order/catalog/public/vps?ovhSubsidiary=FR" | jq -c '.plans[] | select(.planCode=="vps-2027-model2") | .addonFamilies[] | {name, mandatory, addons}'
```

VPS 2027: `automatedBackup` (standard `-1-` or premium `-7-`) and `storage` (`local` or `remote`) are mandatory.

## SSH key (public_ssh_key, image_id)

The order API takes no SSH key. So the provider orders the VPS, waits for the delivery,
then reinstalls it (`/rebuild`) with `image_id` and the key. Without `image_id` this second step fails ("Missing imageId").
The module reads `~/.ssh/id_ed25519.pub` by default; nothing to do in the OVH console.

```sh
# check the key exists (otherwise: ssh-keygen -t ed25519)
cat ~/.ssh/id_ed25519.pub
```

### Find the image id

Account calls are signed with the 3 API keys: the function below does it, in a shell where the keys are loaded.

```sh
# shell with the OVH keys (exit to leave)
infisical run --env=prod -- zsh

# signed GET on the OVH API: ovh_get /path
ovh_get() {
  local url="https://eu.api.ovh.com/1.0$1"
  local ts=$(curl -s https://eu.api.ovh.com/1.0/auth/time)
  local sig='$1$'$(printf '%s' "$OVH_APPLICATION_SECRET+$OVH_CONSUMER_KEY+GET+$url++$ts" | shasum -a 1 | cut -d' ' -f1)
  curl -s "$url" -H "X-Ovh-Application: $OVH_APPLICATION_KEY" -H "X-Ovh-Consumer: $OVH_CONSUMER_KEY" \
    -H "X-Ovh-Timestamp: $ts" -H "X-Ovh-Signature: $sig"
}

# images installable on an existing VPS: id, then name
for id in $(ovh_get /vps/vps-26e8edd4.vps.ovh.ca/images/available | jq -r '.[]'); do
  ovh_get /vps/vps-26e8edd4.vps.ovh.ca/images/available/$id | jq -r '"\(.id)\t\(.name)"'
done
```

- `auth/time`: OVH's clock; the signature is refused if the timestamp is off.
- signature: `$1$` + SHA-1 of `secret+consumer+METHOD+URL+body+timestamp` (empty body for a GET).
- an image id needs an existing VPS to be listed: take it from any VPS of the same plan.

### Machine created without a key

User `debian`, password received by email.

```sh
# 1st login: OVH forces a password change
# (email password, the same again, then the new one twice; the connection closes)
ssh debian@<host>
# install the key (asks for the password once)
ssh-copy-id -i ~/.ssh/id_ed25519.pub debian@<host>
```

Or from the OVH manager: Reinstall, Debian 13, with the SSH key (free).

## Result in the .tf

```hcl
public_ssh_key = file(pathexpand("~/.ssh/id_ed25519.pub")) # set at creation
image_id       = "<Debian 13 id>"                          # reinstalled after delivery, with the key

plan = [{
  plan_code    = "vps-2027-model2"
  duration     = "P1M"     # billed monthly
  pricing_mode = "default" # upfront6 / upfront12 = commitment
  configuration = [
    { label = "vps_datacenter", value = "GRA" },
    { label = "vps_os", value = "Debian 13" },
  ]
}]

plan_option = [
  { plan_code = "option-auto-backup-2027-1-model2", duration = "P1M", pricing_mode = "default", quantity = 1 },
  { plan_code = "option-storage-local-2027-model2", duration = "P1M", pricing_mode = "default", quantity = 1 },
]
```

Fields reference: https://search.opentofu.org/provider/ovh/ovh

## Good to know

- VPS order: 10 to 30 min (order → payment → delivery → OS).
- `upfront6`: 6-month commitment, a termination takes effect at the end of the 6 months.
- Automatic renewal, set in the customer area, not in OpenTofu.
- Debian: login as `debian` (sudo), not `root`.
