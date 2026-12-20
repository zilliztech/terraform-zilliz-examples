mock_provider "azurerm" {}

variables {
  private_endpoint_name      = "test-pe"
  location                   = "southeastasia"
  resource_group_name        = "test"
  subnet_id                  = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test/providers/Microsoft.Network/virtualNetworks/test/subnets/pe"
  vnet_id                    = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/test/providers/Microsoft.Network/virtualNetworks/test"
  privatelink_resource_alias = "mock.azure.privatelinkservice"
}

run "production_private_tunnel" {
  command = plan

  assert {
    condition     = output.private_dns_zone_name == "cloud-tunnel.az-southeastasia.byoc.cloud.zilliz.com"
    error_message = "The production zone must match the AKS agent's private tunnel hostname."
  }
}

run "uat_private_tunnel" {
  command = plan

  variables {
    env      = "UAT"
    location = "westus3"
  }

  assert {
    condition     = output.private_dns_zone_name == "cloud-tunnel.az-westus3.byoc.cloud-uat3.zilliz.com"
    error_message = "The UAT zone must match the AKS agent's private tunnel hostname."
  }
}
