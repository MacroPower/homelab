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
