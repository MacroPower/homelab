# Fetch secrets from Doppler
data "doppler_secrets" "this" {
  project = "cloudflare"
  config  = "jacobcolvin-com_zone"
}

locals {
  # Import IDs cannot be sensitive, and the zone ID is not a credential.
  zone_id = nonsensitive(data.doppler_secrets.this.map.DNS_ZONE_ID)
}
