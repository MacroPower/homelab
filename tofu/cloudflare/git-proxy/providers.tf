terraform {
  required_providers {
    doppler = {
      source = "DopplerHQ/doppler"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
  }
}

provider "doppler" {
  doppler_token = var.doppler_token
}

provider "cloudflare" {
  api_token = data.doppler_secrets.this.map.API_TOKEN
}
