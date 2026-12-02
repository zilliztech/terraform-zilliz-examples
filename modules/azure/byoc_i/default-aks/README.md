# Azure Milvus AKS Module

This Terraform module creates an Azure Kubernetes Service (AKS) cluster specifically configured for running Milvus vector database workloads.

## Features

- **Private AKS Cluster** with private API server endpoint
- **Multiple Node Pools** optimized for different Milvus components (core, search, index, fundamental)
- **Auto-scaling** support for workload-based scaling
- **Network Integration** with existing VNet and subnets
- **Security Features** including RBAC, workload identity, and OIDC
- **Maintenance Identity** for cluster management operations
- **Storage Identity Integration** for accessing Azure Storage

## Node Pools

The module creates a default node pool (`agentpool`) and four additional node pools:

| Node Pool | Purpose | VM Size | Count | Auto-scaling |
|-----------|---------|---------|-------|--------------|
| `agentpool` | System components | Configurable | Configurable | Configurable |
| `core` | Core services | Standard_D4as_v5 | 1-50 | ✅ |
| `search` | Search workloads | Standard_L16s_v3 | 0-100 | ✅ |
| `index` | Index building | Standard_D8s_v5 | 0-100 | ✅ |
| `fundamental` | Fundamental services | Standard_D4as_v5 | 0-6 | ✅ |

**Note:** Node pool configurations can be customized via the `k8s_node_groups` variable. The `node_count` attribute is ignored after initial creation (lifecycle ignore_changes).

## Usage

```hcl
module "milvus_aks" {
  source = "../../modules/azure/standard-aks"

  prefix_name        = "zilliz-byoc"
  cluster_name       = "milvus-az-eastus-1"
  location           = "East US"
  resource_group_name = "rg-zilliz-byoc"
  subnet_id          = "/subscriptions/.../subnets/milvus"
  vnet_id            = "/subscriptions/.../virtualNetworks/vnet-name"
  storage_identity_id = "/subscriptions/.../userAssignedIdentities/storage-identity"
  kubernetes_version  = "1.32.4"

  # Default node pool configuration
  default_node_pool = {
    vm_size             = "Standard_D4as_v5"
    node_count          = 1
    min_count           = 1
    max_count           = 5
    enable_auto_scaling = true
  }

  # Additional node pools (k8s_node_groups)
  k8s_node_groups = {
    core = {
      vm_size         = "Standard_D4as_v5"
      min_size        = 1
      max_size        = 50
      desired_size    = 1
      os_disk_size_gb = 128
      os_disk_type    = "Managed"
    }
    search = {
      vm_size         = "Standard_L16s_v3"
      min_size        = 0
      max_size        = 100
      desired_size    = 0
      os_disk_size_gb = 160
      os_disk_type    = "Ephemeral"
    }
    # ... add more node groups as needed
  }

  custom_tags = {
    Environment = "Production"
    Project     = "Zilliz-BYOC"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| prefix_name | Prefix name for resource naming (e.g., 'zilliz-byoc') | `string` | `""` | no |
| cluster_name | Name of the AKS cluster | `string` | n/a | yes |
| location | Azure region where the AKS cluster will be created | `string` | n/a | yes |
| resource_group_name | Name of the resource group | `string` | n/a | yes |
| subnet_id | ID of the subnet where the AKS cluster will be deployed | `string` | n/a | yes |
| vnet_id | Resource ID of the virtual network (required for maintenance identity role assignments) | `string` | n/a | yes |
| storage_identity_id | Resource ID of the storage identity (required for federated credential management) | `string` | n/a | yes |
| kubernetes_version | Kubernetes version for the AKS cluster (uses latest if not specified) | `string` | `null` | no |
| service_cidr | CIDR for Kubernetes services | `string` | `"10.255.0.0/16"` | no |
| default_node_pool | Configuration for the default node pool | `object` | See below | no |
| k8s_node_groups | Configuration for Kubernetes node groups (core, search, index, fundamental) | `map(object)` | See below | no |
| agent_tag | Agent image tag | `string` | n/a | yes |
| env | Environment name | `string` | `""` | no |
| dataplane_id | Dataplane ID | `string` | `""` | no |
| enable_private_endpoint | Whether to enable private endpoint for the AKS cluster | `bool` | `false` | no |
| custom_tags | Custom tags to apply to all resources (merged with Vendor=zilliz-byoc tag) | `map(string)` | `{}` | no |

### default_node_pool object

| Name | Description | Type | Default |
|------|-------------|------|---------|
| vm_size | VM size for nodes | `string` | `"Standard_D4as_v5"` |
| node_count | Initial number of nodes | `number` | `1` |
| min_count | Minimum number of nodes | `number` | `1` |
| max_count | Maximum number of nodes | `number` | `5` |
| enable_auto_scaling | Enable auto-scaling | `bool` | `true` |

### k8s_node_groups object

Each node group supports the following attributes:

| Name | Description | Type |
|------|-------------|------|
| vm_size | VM size for nodes | `string` |
| min_size | Minimum number of nodes | `number` |
| max_size | Maximum number of nodes | `number` |
| desired_size | Desired number of nodes (ignored after creation) | `number` |
| os_disk_size_gb | OS disk size in GB | `number` |
| os_disk_type | OS disk type (Managed or Ephemeral) | `string` |

**Note:** The `desired_size` attribute is ignored after initial creation via lifecycle ignore_changes. Use Azure auto-scaling or manual scaling to change node counts.

## Outputs

| Name | Description |
|------|-------------|
| cluster_id | ID of the AKS cluster |
| cluster_name | Name of the AKS cluster |
| cluster_fqdn | FQDN of the AKS cluster |
| cluster_private_fqdn | Private FQDN of the AKS cluster |
| cluster_portal_fqdn | Portal FQDN of the AKS cluster |
| kube_config | Kubernetes configuration (sensitive) |
| kube_config_host | Kubernetes cluster host (sensitive) |
| kube_config_client_key | Kubernetes client key (sensitive) |
| kube_config_client_certificate | Kubernetes client certificate (sensitive) |
| kube_config_cluster_ca_certificate | Kubernetes cluster CA certificate (sensitive) |
| node_resource_group | Name of the node resource group |
| identity | Identity of the AKS cluster |
| node_pool_ids | Map of node pool names to IDs (core, search, index, fundamental) |
| node_pool_names | List of all additional node pool names |
| oidc_issuer_url | OIDC Issuer URL of the AKS cluster |
| oidc_issuer_url_last_two_segments | Last two segments of OIDC Issuer URL (for milvus.openid configuration) |
| kubelet_identity | Kubelet identity of the AKS cluster |
| maintenance_identity_id | ID of the maintenance user assigned managed identity |
| maintenance_identity_client_id | Client ID of the maintenance user assigned managed identity |
| maintenance_identity_principal_id | Principal ID of the maintenance user assigned managed identity |
| agentpool_identity_client_id | Client ID of the AKS agentpool managed identity |
| agentpool_identity_id | ID of the AKS agentpool managed identity |
| azurepolicy_identity_client_id | Client ID of the AKS azurepolicy managed identity |
| azurepolicy_identity_id | ID of the AKS azurepolicy managed identity |

## Prerequisites

1. **VNet and Subnet**: The subnet specified in `subnet_id` must exist
2. **Resource Group**: The resource group must exist
3. **Permissions**: Sufficient permissions to create AKS resources
4. **Azure CLI**: For kubectl access after deployment

## Post-deployment

After successful deployment:

1. **Get kubeconfig**:
   ```bash
   az aks get-credentials --resource-group <resource-group> --name <cluster-name>
   ```

2. **Verify cluster**:
   ```bash
   kubectl get nodes
   kubectl get nodes --show-labels
   ```

3. **Deploy Milvus**: Use the appropriate node selectors for different components:
   - `node-role/milvus=true` for Milvus components
   - `node-role/etcd=true` for etcd
   - `node-role/pulsar=true` for Pulsar
   - `node-role/index-pool=true` for index building

## Security Considerations

- **Private Cluster**: API server is not accessible from the internet (private_cluster_enabled = true)
- **RBAC**: Role-based access control is enabled
- **OIDC**: OpenID Connect issuer is enabled for workload identity
- **Network Policies**: Azure network policies are enabled
- **System Assigned Identity**: Cluster uses system-assigned managed identity
- **Maintenance Identity**: Separate user-assigned identity for maintenance operations
- **DNS Service IP**: Hardcoded to 10.255.0.10 (derived from service_cidr)

## Cost Optimization

- **Auto-scaling**: Node pools scale based on demand (min_size/max_size)
- **Right-sizing**: VM sizes are optimized for each workload type
- **Ephemeral OS**: Used for search node pool for better performance
- **Node Count Management**: `desired_size` is ignored after creation - use auto-scaling or manual scaling

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Providers

| Name | Version |
|------|---------|
| azurerm | >= 3.0 |

## Resources

- [azurerm_kubernetes_cluster](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster)
- [azurerm_kubernetes_cluster_node_pool](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/kubernetes_cluster_node_pool)

## Customer-managed disk SSE

Optional inputs:

```hcl
enable_cmk_sse = true # default; false ignores the supplied key
customer_managed_key = {
  key_vault_id = "/subscriptions/<subscription-id>/resourceGroups/<rg>/providers/Microsoft.KeyVault/vaults/<vault>"
  key_name     = "byoc-disk-key"
  # key_version = "0123456789abcdef0123456789abcdef" # optional pin
}
```

No key (`null`, the default) uses platform encryption, even when the switch is
true. Azure's mandatory SSE cannot be disabled. These inputs are independent of
the Storage Account module's Blob CMK inputs.

When active, this module provisions DES, a key-authorized identity, and an AKS
control-plane identity with DES Reader and subnet Network Contributor before
creating AKS. The existing resource-group network permission targets the same
control-plane identity. When inactive, the existing SystemAssigned identity is
preserved. `disk_encryption_set_id` outputs DES ID, or null in platform mode.

The cluster-level DES covers all OS pools, including Ephemeral search nodes.
New Azure Disk CSI volumes can inherit the cluster DES; existing PVCs are not
migrated. Local temporary NVMe disks and host encryption are outside this change.
Adding/removing/changing the DES ID forces AKS replacement. Do not apply such a
change to an existing deployment without planning migration.

Omitting a key version enables DES automatic rotation. Supplying a version pins
it. Ephemeral OS nodes need upgrade/reimage/recreation to adopt a new version;
keep previous versions enabled until adoption is complete.

See the [deployment guide](../../../../examples/azure-project-byoc-I/README.md#server-side-encryption-blob-and-aks-disks)
for prerequisites, configuration combinations, rotation and verification.
Requires Terraform >= 1.3, AzureRM >= 4.0 and < 5.0. Offline tests use Terraform
>= 1.7: `terraform init -backend=false`, `terraform validate`, `terraform test`.

### Registration metadata output

`disk_sse_config` exports effective DES/key identifiers and rotation settings for
`ext_config.disk_sse` in the Azure BYOC-I example. It is null for platform keys
or when `enable_cmk_sse` is false, even if a custom key is supplied. It never
exports key material. See the deployment guide for the creation-only persistence
semantics and lack of automatic backfill or synchronization.

### Search node initialization

AKS manages the search node pool's VMSS bootstrap data. Do not replace its
`osProfile.customData`: new nodes can boot without completing AKS initialization
and repeatedly fail to register. The Azure paas-deploy bootstrap installs
cloud-daemon, which initializes local NVMe RAID0/XFS and migrates
`/var/lib/kubelet` after the node joins Kubernetes. Keep the search pool's
`node-role/diskANN=true` label and use a cloud-daemon image containing Azure NVMe
migration support. The daemon's admission checks and migration status must pass
before the node is available for business workloads.

Deploy this module together with the paas-deploy Azure change that removes the
legacy `search-restart` job. No VMSS scale-to-zero operation is needed for disk
initialization. The old script used `fs.aio-max-nr=10485760`, above the AKS API maximum.
Use the supported maximum `6553500` through
AKS `linux_os_config.sysctl_config`. The deprecated `search_userdata_patch_output` is now null.

For existing pools, removing the Terraform action does not restore customData
already written to the VMSS. Applying this change alone is insufficient to repair
those pools. Use an AKS-managed node-pool replacement/recreation procedure that
preserves the intended pool configuration and Terraform ownership, after checking
workloads and local data. Verify node registration and cloud-daemon migration
before moving workloads. Do not set customData to an empty value or copy bootstrap
credentials from another pool.
