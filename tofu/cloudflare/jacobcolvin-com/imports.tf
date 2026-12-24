# These blocks adopt the resources that existed before this stack. Remove the
# file after the first apply.

import {
  for_each = {
    "185.199.108.153"     = "9d68e54d7bb496c5d13fb39f595a62ea"
    "185.199.109.153"     = "3d90e42df32f17a7b3175376a62e38fd"
    "185.199.110.153"     = "c2a9b39a7c1a0ea92c5fd35e05981af7"
    "185.199.111.153"     = "cd6a3fe6df60662cfd0babb02a19305d"
    "2606:50c0:8000::153" = "e4889a4b48ba0af6bc2e6759f5d28cd1"
    "2606:50c0:8001::153" = "9cc4a480fca8f4928b14a2b0c3197165"
    "2606:50c0:8002::153" = "e817bb2429215590868ab54ee0d27403"
    "2606:50c0:8003::153" = "d2baea6ddfb9a272391fd6f159e1fa7b"
  }

  to = cloudflare_dns_record.apex[each.key]
  id = "${local.zone_id}/${each.value}"
}

import {
  to = cloudflare_dns_record.www
  id = "${local.zone_id}/1a74e10c2399f2f7d3aba62a890a8d23"
}

import {
  for_each = {
    "aspmx.l.google.com"      = "24b48aea71fd05b9bbc0efc1916a10fd"
    "alt1.aspmx.l.google.com" = "0d4869e859d4553844812952eca50ba0"
    "alt2.aspmx.l.google.com" = "0320aa342bd408f8889736094f57b3f4"
    "aspmx2.googlemail.com"   = "d70dbbdabfbbdffb6bfe995df23bff03"
    "aspmx3.googlemail.com"   = "3b7157f2c98464731322593fb642a858"
  }

  to = cloudflare_dns_record.mx[each.key]
  id = "${local.zone_id}/${each.value}"
}

import {
  for_each = local.zone_settings

  to = cloudflare_zone_setting.this[each.key]
  id = "${local.zone_id}/${each.key}"
}

import {
  to = cloudflare_zone_setting.security_header
  id = "${local.zone_id}/security_header"
}

import {
  to = cloudflare_ruleset.config
  id = "zones/${local.zone_id}/a17cf23e68304c34ae4142743ad0e8dd"
}
