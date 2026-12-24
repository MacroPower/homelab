locals {
  zone_settings = {
    always_use_https         = "on"
    automatic_https_rewrites = "on"
    browser_check            = "on"
    early_hints              = "off"
    hotlink_protection       = "on"
    http3                    = "off"
    min_tls_version          = "1.2"
    polish                   = "off"
    security_level           = "medium"
    webp                     = "off"

    # GitHub Pages does not serve a valid certificate for jacobcolvin.com, so
    # "strict" makes the site fail with error 526.
    ssl = "full"
  }
}

resource "cloudflare_zone_setting" "this" {
  for_each = local.zone_settings

  zone_id    = local.zone_id
  setting_id = each.key
  value      = each.value
}

resource "cloudflare_zone_setting" "security_header" {
  zone_id    = local.zone_id
  setting_id = "security_header"
  value = {
    strict_transport_security = {
      enabled            = true
      max_age            = 15552000 # 180 days
      include_subdomains = false
      preload            = false
      nosniff            = true
    }
  }
}
