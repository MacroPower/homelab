# The git-proxy stack owns the go, git, tap, nur, and oci records, and the auth
# stack owns the auth record.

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

# Mail that Google sends has no DKIM signature for the domain until a
# google._domainkey record exists. Keep the policy at none until then, because
# forwarded mail fails SPF.
resource "cloudflare_dns_record" "dmarc" {
  zone_id = local.zone_id
  name    = "_dmarc.jacobcolvin.com"
  type    = "TXT"
  content = "\"v=DMARC1; p=none\""
  ttl     = 1
  proxied = false
}
