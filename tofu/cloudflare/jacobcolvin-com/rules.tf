resource "cloudflare_ruleset" "config" {
  zone_id = local.zone_id
  name    = "default"
  kind    = "zone"
  phase   = "http_config_settings"

  rules = [
    {
      ref         = "1c51b36106414bbca78cad62c035771b"
      description = "Disable CAPTCHA for Helm Index"
      expression  = "(starts_with(http.request.uri, \"/helm-charts\"))"
      action      = "set_config"
      enabled     = true
      action_parameters = {
        security_level = "essentially_off"
      }
    },
    {
      ref         = "01785ca364b34d24af82de9d71733558"
      description = "Allow auth0"
      expression  = "(http.referer eq \"https://cdn.auth0.com/\")"
      action      = "set_config"
      enabled     = true
      action_parameters = {
        bic                = false
        hotlink_protection = false
      }
    },
  ]
}

# The git-proxy hosts are out of scope, because a false positive there breaks
# go get, git, and OCI clients.
resource "cloudflare_ruleset" "waf_managed" {
  zone_id = local.zone_id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_firewall_managed"

  rules = [
    {
      ref         = "cloudflare_managed_ruleset"
      description = "Cloudflare Managed Ruleset"
      expression  = "(http.host in {\"jacobcolvin.com\" \"www.jacobcolvin.com\"})"
      action      = "execute"
      enabled     = true
      action_parameters = {
        id = "efb7b8c949ac4650a09736fc376e9aee"
      }
    },
  ]
}
