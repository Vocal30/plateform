terraform {
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = ">= 2.7.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.0.0"
    }
    ansible = {
      source  = "ansible/ansible"
      version = ">= 1.3.0"
    }
  }
}

provider "ovh" {
  endpoint = "ovh-eu" # European API; keys come from the OVH_* variables
}

provider "cloudflare" {} # token from CLOUDFLARE_API_TOKEN