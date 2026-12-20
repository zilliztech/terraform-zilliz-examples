locals {
  private_dns_domain    = var.private_dns_domain != "" ? "${trimsuffix(var.private_dns_domain, ".")}." : ""
  private_dns_zone_name = var.private_dns_zone_name != "" ? var.private_dns_zone_name : substr("${var.prefix_name}-psc-dns", 0, 63)
}
