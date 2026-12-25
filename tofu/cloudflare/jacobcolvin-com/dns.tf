# The git-proxy stack owns the go, git, tap, nur, and oci records, and the auth
# stack owns the auth record.
#
# Spectrum owns the tui record. It creates the record from a Spectrum
# application that sends SSH connections to the tui Worker, which the
# macropower.github.io repository deploys. OpenTofu does not manage that
# application, because cloudflare_spectrum_application sends Enterprise fields
# that the API rejects on a Pro zone:
# https://github.com/cloudflare/terraform-provider-cloudflare/issues/7543
#
# This command creates the application. "cf workers scripts search --name tui"
# prints the Worker ID.
#
#   cf spectrum apps create --zone jacobcolvin.com --body '{
#     "dns": {"type": "CNAME", "name": "tui.jacobcolvin.com"},
#     "protocol": "tcp/22",
#     "traffic_type": "worker",
#     "origin_worker_id": "<worker id>"
#   }'

locals {
  # https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site
  github_pages = {
    "185.199.108.153"     = "A"
    "185.199.109.153"     = "A"
    "185.199.110.153"     = "A"
    "185.199.111.153"     = "A"
    "2606:50c0:8000::153" = "AAAA"
    "2606:50c0:8001::153" = "AAAA"
    "2606:50c0:8002::153" = "AAAA"
    "2606:50c0:8003::153" = "AAAA"
  }

  google_mx = {
    "aspmx.l.google.com"      = 1
    "alt1.aspmx.l.google.com" = 5
    "alt2.aspmx.l.google.com" = 5
    "aspmx2.googlemail.com"   = 10
    "aspmx3.googlemail.com"   = 10
  }
}

resource "cloudflare_dns_record" "apex" {
  for_each = local.github_pages

  zone_id = local.zone_id
  name    = "jacobcolvin.com"
  type    = each.value
  content = each.key
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "www" {
  zone_id = local.zone_id
  name    = "www.jacobcolvin.com"
  type    = "CNAME"
  content = "macropower.github.io"
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "mx" {
  for_each = local.google_mx

  zone_id  = local.zone_id
  name     = "jacobcolvin.com"
  type     = "MX"
  content  = each.key
  priority = each.value
  ttl      = 1
  proxied  = false
}

# Google is the only service that sends mail for the domain. The apex can hold
# only one SPF record, so add the include of another sender to this one.
resource "cloudflare_dns_record" "spf" {
  zone_id = local.zone_id
  name    = "jacobcolvin.com"
  type    = "TXT"
  content = "\"v=spf1 include:_spf.google.com ~all\""
  ttl     = 1
  proxied = false
}

locals {
  # The public key from the Google Admin console, under Apps > Google Workspace
  # > Gmail > Authenticate email.
  google_dkim = "v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAiLHZUa1x3uKFfEv+Vp69gd1GkWosXQczs/HvZh5ONBmKFiiemSQwwbTCNVy65W69WzsqcDSH8uP+V15GRE97lWuxRkYby/1fQo8OgxxU663lL1uxa75JuHpcBkef/yQHUdlF0mqtvsn8FYMNe9i5391GFeZ6ID++hGuPZdEYN+1vk5vMTWvGfZZluzC0kLZoAoAv/769p5+eTGWNUmKu5VI1q2QseQxnk652rG8z51tETJKXWPbFX1F2L3uu+zkmLBEdijKOQdFFfgROmKCDdZ5k+3cUPxkPHA+4rvWMN9EE65nu23JOSRfnrqqhfqqTpVnIqzev2S1ffMRy+lwIXwIDAQAB"
}

resource "cloudflare_dns_record" "google_dkim" {
  zone_id = local.zone_id
  name    = "google._domainkey.jacobcolvin.com"
  type    = "TXT"
  # One string of a TXT record holds at most 255 characters.
  content = join(" ", [for s in regexall(".{1,255}", local.google_dkim) : "\"${s}\""])
  ttl     = 1
  proxied = false
}

# Cloudflare DMARC Management reads the reports sent to the rua address. The
# rua_prefix field of the zone's email/auth/dmarc-reports API endpoint gives
# the part before the @. Keep the policy at none until the reports show that
# every legitimate sender passes.
resource "cloudflare_dns_record" "dmarc" {
  zone_id = local.zone_id
  name    = "_dmarc.jacobcolvin.com"
  type    = "TXT"
  content = "\"v=DMARC1; p=none; rua=mailto:0f9f7c3ead5040c398b4ab304c2b7e8a@dmarc-reports.cloudflare.net\""
  ttl     = 1
  proxied = false
}
