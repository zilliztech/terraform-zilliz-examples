# Azure Private Link Module

This Terraform module creates an Azure Private Endpoint for connecting to Zilliz Cloud BYOC services, along with the necessary Private DNS Zone and DNS records.

## Features

- Creates Private Endpoint for Zilliz Cloud BYOC connectivity
- Creates Private DNS Zone for DNS resolution
- Links Private DNS Zone to Virtual Network
- Creates DNS A record pointing to the private endpoint IP
- Automatically configures DNS zone name based on Azure region
- Uses the regional Zilliz Cloud Private Link Service alias supplied by the caller

## Resources Created

- `azurerm_private_endpoint` - Private endpoint for Zilliz Cloud connection
- `azurerm_private_dns_zone` - Private DNS zone for name resolution
- `azurerm_private_dns_zone_virtual_network_link` - Links DNS zone to VNet
- `azurerm_private_dns_a_record` - DNS A record for root domain (@)

## Usage

Use the Azure region code for both the API lookup and the private endpoint.

```hcl
data "zillizcloud_byoc_vpc_endpoint_service" "this" {
  cloud_id = "azure"
  region   = var.azure_region
}

module "zilliz_private_endpoint" {
  source = "../../modules/azure/byoc_i/default-privatelink"

  private_endpoint_name      = "zilliz-byoc-pe"
  location                   = var.azure_region
  resource_group_name        = "rg-zilliz-byoc"
  subnet_id                  = "/subscriptions/.../subnets/privatelink"
  vnet_id                    = "/subscriptions/.../virtualNetworks/vnet-name"
  privatelink_resource_alias = data.zillizcloud_byoc_vpc_endpoint_service.this.endpoint_service

  custom_tags = {
    Environment = "Production"
    Project     = "Zilliz-BYOC"
  }
}
```

## DNS Zone Configuration

The module builds the zone name as `cloud-tunnel.az-{region-short}.{domain-suffix}`. It reads `Azure.private_zone_domain_suffix` from `../../../conf-uat.yaml` for UAT and `../../../conf.yaml` for production.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| private_endpoint_name | Name of the private endpoint | `string` | n/a | yes |
| location | Azure region where the private endpoint will be created | `string` | n/a | yes |
| resource_group_name | Name of the resource group | `string` | n/a | yes |
| subnet_id | ID of the subnet where the private endpoint will be created | `string` | n/a | yes |
| vnet_id | ID of the virtual network to link DNS zones to | `string` | n/a | yes |
| privatelink_resource_alias | Zilliz Cloud Private Link Service alias for the Azure region | `string` | n/a | yes |
| env | Environment used for the DNS zone suffix | `string` | `"Production"` | no |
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

1. Configure the Zilliz Cloud provider with access to the BYOC endpoint service for the selected region when using the lookup above.

2. **Subnet**: The subnet specified in `subnet_id` must exist and be in the same VNet as `vnet_id`

3. **Resource Group**: The resource group must exist

## Notes

- The private endpoint is configured with `is_manual_connection = true` because it connects via `private_connection_resource_alias`, which requires this setting. However, since the user's subscription is already added to the Zilliz Cloud Private Link Service allow list, the connection will be auto-approved in practice.
- DNS zone registration is disabled (`registration_enabled = false`)
- The DNS A record uses TTL of 300 seconds
- The private endpoint connection name is automatically generated as `{private_endpoint_name}-connection`
- The DNS zone group name is automatically generated as `{private_endpoint_name}-dns-zone-group`
