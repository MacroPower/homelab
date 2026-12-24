# Cloudflare is also the registrar of the domain, so it publishes the DS record
# at the .com registry.
resource "cloudflare_zone_dnssec" "this" {
  zone_id = local.zone_id
  status  = "active"
}
