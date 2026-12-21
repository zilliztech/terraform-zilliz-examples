# Azure Private Link Module

This Terraform module creates an Azure Private Endpoint for connecting to Zilliz Cloud BYOC services, along with the necessary Private DNS Zone and DNS records.

## Features

- Creates Private Endpoint for Zilliz Cloud BYOC connectivity
- Creates Private DNS Zone for DNS resolution
- Links Private DNS Zone to Virtual Network
- Creates DNS A record pointing to the private endpoint IP
- Automatically configures DNS zone name based on Azure region
- Accepts a Zilliz Cloud Private Link Service alias from the caller, with environment configuration as a fallback

## Resources Created

- `azurerm_private_endpoint` - Private endpoint for Zilliz Cloud connection
- `azurerm_private_dns_zone` - Private DNS zone for name resolution
- `azurerm_private_dns_zone_virtual_network_link` - Links DNS zone to VNet
- `azurerm_private_dns_a_record` - DNS A record for root domain (@)

## Usage

The [Azure BYOC-I example](../../../../examples/azure-project-byoc-I) looks up the regional Private Link Service alias when Private Link is enabled and no alias is configured. The supplied YAML files contain no aliases. When calling this module directly, pass the alias for the selected region.

```hcl
variable "privatelink_resource_alias" {
  type = string
}

module "zilliz_private_endpoint" {
  source = "../../modules/azure/byoc_i/default-privatelink"

  private_endpoint_name      = "zilliz-byoc-pe"
  location                   = "southeastasia"
  resource_group_name        = "rg-zilliz-byoc"
  subnet_id                  = "/subscriptions/.../subnets/privatelink"
  vnet_id                    = "/subscriptions/.../virtualNetworks/vnet-name"
  privatelink_resource_alias = var.privatelink_resource_alias

  custom_tags = {
    Environment = "Production"
    Project     = "Zilliz-BYOC"
  }
}
```

## DNS Zone Configuration

The module builds the zone name as `cloud-tunnel.az-{region-short}.{domain-suffix}`. It reads `Azure.private_zone_domain_suffix` from `../../../conf-uat.yaml` for UAT and `../../../conf.yaml` for production.

The zone must match the AKS agent's private tunnel hostname. For example, production in Southeast Asia uses `cloud-tunnel.az-southeastasia.byoc.cloud.zilliz.com`. The zone's `@` A record points to the private endpoint IP.

For existing deployments, review the Terraform plan for DNS zone replacement. If you created the matching zone, A record or VNet link manually, reconcile those resources with Terraform state before applying.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| private_endpoint_name | Name of the private endpoint | `string` | n/a | yes |
| location | Azure region where the private endpoint will be created | `string` | n/a | yes |
| resource_group_name | Name of the resource group | `string` | n/a | yes |
| subnet_id | ID of the subnet where the private endpoint will be created | `string` | n/a | yes |
| vnet_id | ID of the virtual network to link DNS zones to | `string` | n/a | yes |
| env | Selects the production or UAT DNS suffix | `string` | `"Production"` | no |
| privatelink_resource_alias | Regional alias. Required unless supplied by a custom `Azure.zilliz_byoc_privatelink_resource_alias` map | `string` | `""` | no |
| custom_tags | Custom tags to apply to all resources (merged with Vendor=zilliz-byoc tag) | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| private_endpoint_id | ID of the private endpoint |
| private_endpoint_name | Name of the private endpoint |
| private_endpoint_network_interface_id | ID of the network interface associated with the private endpoint |
| private_dns_zone_id | ID of the created private DNS zone |
| private_dns_zone_name | Name of the created private DNS zone |
| private_dns_zone_vnet_link_id | ID of the DNS zone virtual network link |
| private_endpoint_ip_address | IP address of the private endpoint (sensitive) |

## Prerequisites

1. The selected environment configuration must define `Azure.private_zone_domain_suffix`.

2. **Subnet**: The subnet specified in `subnet_id` must exist and be in the same VNet as `vnet_id`

3. **Resource Group**: The resource group must exist

## Notes

- Connecting by alias requires `is_manual_connection = true`. Check that the target Private Link Service lists the customer subscription for auto-approval. If the connection stays pending, ask the service owner to review the request.
- DNS zone registration is disabled (`registration_enabled = false`)
- The DNS A record uses TTL of 300 seconds
- The private endpoint connection name is automatically generated as `{private_endpoint_name}-connection`
- The DNS zone group name is automatically generated as `{private_endpoint_name}-dns-zone-group`
