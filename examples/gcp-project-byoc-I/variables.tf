variable "project_id" {
  description = "Zilliz Cloud BYOC project ID."
  type        = string
  nullable    = false
}

variable "dataplane_id" {
  description = "Zilliz Cloud BYOC-I dataplane ID."
  type        = string
  nullable    = false
}

variable "gcp_project_id" {
  description = "Customer GCP project ID."
  type        = string
  nullable    = false
}

variable "gcp_region" {
  description = "Optional explicit GCP region. Must match the region configured for the Zilliz Cloud dataplane."
  type        = string
  default     = ""
}

variable "image_repo_url" {
  description = "Optional image repository base URL for BYOC-I booter and cloud-agent images, without image name or tag. For example: us-docker.pkg.dev/<project>/<repository>."
  type        = string
  default     = ""
}

variable "booter_image" {
  description = "Optional container image for the GCP-capable BYOC-I booter. Defaults by env when unset."
  type        = string
  default     = ""
}

variable "booter_source_image" {
  description = "Compute Engine source image used for the booter VM. Set this to an approved image when compute.trustedImageProjects disallows cos-cloud."
  type        = string
  default     = "projects/cos-cloud/global/images/family/cos-stable"

  validation {
    condition     = can(regex("^projects/[^/]+/global/images/(family/)?[^/]+$", var.booter_source_image))
    error_message = "booter_source_image must be a full Compute Engine image or image-family path."
  }
}

variable "gcp_zones" {
  description = "GCP zones used by GKE node pools. Defaults to <settings region>-a/b/c."
  type        = list(string)
  default     = null
}

variable "vpc_cidr" {
  description = "CIDR block for the customer VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "network_project_id" {
  description = "Project that owns the VPC. Defaults to gcp_project_id. Set to a Shared VPC host project ID for Shared VPC mode."
  type        = string
  default     = ""
}

variable "vpc_mode" {
  description = "VPC lifecycle mode: create or existing. Shared VPC requires existing."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing"], var.vpc_mode)
    error_message = "vpc_mode must be create or existing."
  }
}

variable "subnet_mode" {
  description = "Primary GKE subnet lifecycle mode: create or existing."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing"], var.subnet_mode)
    error_message = "subnet_mode must be create or existing."
  }
}

variable "lb_subnet_mode" {
  description = "Create, reuse, or disable the regional managed proxy subnet. In existing mode, omit lb_subnet.name to discover the active subnet in the selected VPC and region."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing", "disabled"], var.lb_subnet_mode)
    error_message = "lb_subnet_mode must be create, existing, or disabled."
  }
}

variable "customer_vpc_name" {
  description = "VPC name override. Required when vpc_mode is existing."
  type        = string
  default     = ""
}

variable "create_cloud_nat" {
  description = "Create a dedicated Cloud Router, external IP, and Cloud NAT for the BYOC-I primary subnet. Disable if existing networking already provides egress."
  type        = bool
  default     = true
}

variable "create_firewall_rules" {
  description = "Create the BYOC-I health-check and internal firewall rules in the network project."
  type        = bool
  default     = true
}

variable "manage_shared_vpc_iam" {
  description = "Manage the Shared VPC hostServiceAgentUser and subnet networkUser grants required by GKE. Only used when network_project_id differs from gcp_project_id."
  type        = bool
  default     = true
}

variable "customer_gke_cluster_name" {
  description = "Optional GKE cluster name override. Required when gke_mode is existing."
  type        = string
  default     = ""
}

variable "gke_mode" {
  description = "GKE cluster lifecycle mode. create provisions the cluster and node pools; existing reads an existing cluster and only provisions BYOC-I node pools."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing"], var.gke_mode)
    error_message = "gke_mode must be create or existing."
  }
}

variable "customer_bucket_name" {
  description = "Optional customer GCS bucket name. Required when bucket_mode is existing."
  type        = string
  default     = ""
}

variable "service_account_mode" {
  description = "Service account lifecycle mode. create provisions the four BYOC-I service accounts; existing reads customer-managed accounts."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing"], var.service_account_mode)
    error_message = "service_account_mode must be create or existing."
  }
}

variable "manage_iam" {
  description = "Whether Terraform creates BYOC-I custom roles and manages project/service-account IAM bindings."
  type        = bool
  default     = true
}

variable "bucket_mode" {
  description = "GCS bucket lifecycle mode. create provisions and manages the bucket; existing only reads an existing bucket."
  type        = string
  default     = "create"

  validation {
    condition     = contains(["create", "existing"], var.bucket_mode)
    error_message = "bucket_mode must be create or existing."
  }
}

variable "customer_gke_node_service_account_name" {
  description = "Optional GKE node service account account_id. Required when service_account_mode is existing."
  type        = string
  default     = ""
}

variable "customer_management_service_account_name" {
  description = "Optional maintenance service account account_id. Required when service_account_mode is existing."
  type        = string
  default     = ""
}

variable "customer_storage_service_account_name" {
  description = "Optional storage service account account_id. Required when service_account_mode is existing."
  type        = string
  default     = ""
}

variable "customer_booter_service_account_name" {
  description = "Optional booter VM service account account_id. Required when service_account_mode is existing."
  type        = string
  default     = ""
}

variable "primary_subnet" {
  description = "Optional primary subnet override."
  type = object({
    name = optional(string, "")
    cidr = optional(string, "")
  })
  default = {}
}

variable "pod_subnet" {
  description = "Optional GKE pod secondary range override."
  type = object({
    name = optional(string, "")
    cidr = optional(string, "")
  })
  default = {}
}

variable "service_subnet" {
  description = "Optional GKE service secondary range override."
  type = object({
    mode = optional(string, "secondary-range")
    name = optional(string, "")
    cidr = optional(string, "")
  })
  default = {}

  validation {
    condition = contains(["secondary-range", "gke-managed"], var.service_subnet.mode) && (
      var.service_subnet.mode != "gke-managed" || (var.service_subnet.name == "" && var.service_subnet.cidr == "")
    )
    error_message = "service_subnet.mode must be secondary-range or gke-managed; gke-managed cannot specify name or cidr."
  }
}

variable "lb_subnet" {
  description = "Optional regional managed proxy subnet override."
  type = object({
    name = optional(string, "")
    cidr = optional(string, "")
  })
  default = {}
}

variable "enable_private_link" {
  description = "Whether to create a GCP Private Service Connect endpoint when BYOC-I settings allow it."
  type        = bool
  default     = true
}

variable "gcp_psc_service_attachment_id" {
  description = "Optional PSC service attachment ID. When omitted, Terraform queries the Zilliz Cloud endpoint-service API for the GCP region."
  type        = string
  default     = ""
  nullable    = false
}

variable "enable_private_dns" {
  description = "Whether to create Cloud DNS private records for Private Service Connect service hosts."
  type        = bool
  default     = true
}

variable "gcp_psc_private_dns_domain" {
  description = "Optional Cloud DNS private zone DNS name for PSC service hosts. Defaults to gcp-<region>.byoc.<env_domain>."
  type        = string
  default     = ""
}

variable "gcp_psc_private_dns_record_names" {
  description = "Optional PSC private DNS A record FQDNs. Defaults to cloud-tunnel and cloud-open-api under the PSC private DNS domain."
  type        = list(string)
  default     = []
}

variable "booter_machine_type" {
  description = "Booter VM machine type."
  type        = string
  default     = "e2-small"
}

variable "booter_failure_self_delete_ttl_seconds" {
  description = "Seconds to keep the booter VM after bootstrap failure before self-delete. Set to 0 to delete immediately."
  type        = number
  default     = 7200
}

variable "booter_print_serial_logs_on_apply" {
  description = "Print booter VM serial console logs during terraform apply for troubleshooting. Requires gcloud on the Terraform runner."
  type        = bool
  default     = false
}

variable "agent_server_host" {
  description = "Optional cloud-agent tunnel server host override."
  type        = string
  default     = ""
}

variable "agent_tunnel_host" {
  description = "Optional cloud-agent Kubernetes tunnel host override."
  type        = string
  default     = ""
}

variable "env" {
  description = "Environment name. UAT uses cloud-uat3.zilliz.com, all other values use cloud.zilliz.com."
  type        = string
  default     = "Production"
}

variable "kubernetes_version" {
  description = "Optional GKE Kubernetes version."
  type        = string
  default     = null
}

variable "master_ipv4_cidr_block" {
  description = "CIDR block for the private GKE control plane. Use a unique /28 when peering multiple BYOC-I VPCs."
  type        = string
  default     = "172.16.0.0/28"

  validation {
    condition     = can(cidrhost(var.master_ipv4_cidr_block, 0)) && tonumber(split("/", var.master_ipv4_cidr_block)[1]) == 28
    error_message = "master_ipv4_cidr_block must be a valid /28 CIDR block."
  }
}

variable "gke_enable_private_endpoint" {
  description = "Whether the GKE control plane is accessible only through its private endpoint."
  type        = bool
  default     = true
}

variable "gke_enable_private_nodes" {
  description = "Whether GKE nodes use internal IP addresses only."
  type        = bool
  default     = true
}

variable "gke_enable_ip_alias" {
  description = "Whether to use VPC-native alias IP networking."
  type        = bool
  default     = true
}

variable "gke_workload_pool" {
  description = "GKE Workload Identity pool. Leave empty to use <gcp_project_id>.svc.id.goog."
  type        = string
  default     = ""
}

variable "gke_node_initial_count" {
  description = "Optional initial node count override applied to every BYOC-I node pool."
  type        = number
  default     = null
  validation {
    condition = var.gke_node_initial_count == null ? true : (
      var.gke_node_initial_count >= 0 && floor(var.gke_node_initial_count) == var.gke_node_initial_count
    )
    error_message = "gke_node_initial_count must be null or a non-negative integer."
  }
}

variable "gke_node_disk_size_gb" {
  description = "Optional boot disk size override in GiB applied to every BYOC-I node pool."
  type        = number
  default     = null
  validation {
    condition = var.gke_node_disk_size_gb == null ? true : (
      var.gke_node_disk_size_gb > 0 && floor(var.gke_node_disk_size_gb) == var.gke_node_disk_size_gb
    )
    error_message = "gke_node_disk_size_gb must be null or a positive integer."
  }
}

variable "gke_node_image_type" {
  description = "GKE node image type applied to every BYOC-I node pool."
  type        = string
  default     = "COS_CONTAINERD"
  validation {
    condition     = trimspace(var.gke_node_image_type) != ""
    error_message = "gke_node_image_type must not be empty."
  }
}

variable "gke_release_channel" {
  description = "GKE release channel. Defaults to UNSPECIFIED for compatibility; new customers may need to opt into REGULAR and node auto-upgrade."
  type        = string
  default     = "UNSPECIFIED"
  validation {
    condition     = contains(["UNSPECIFIED", "RAPID", "REGULAR", "STABLE", "EXTENDED"], upper(var.gke_release_channel))
    error_message = "gke_release_channel must be UNSPECIFIED, RAPID, REGULAR, STABLE, or EXTENDED."
  }
}

variable "gke_binary_authorization_evaluation_mode" {
  description = "GKE Binary Authorization evaluation mode. Leave empty to omit the configuration."
  type        = string
  default     = ""
  validation {
    condition     = contains(["", "DISABLED", "PROJECT_SINGLETON_POLICY_ENFORCE"], upper(var.gke_binary_authorization_evaluation_mode))
    error_message = "gke_binary_authorization_evaluation_mode must be empty, DISABLED, or PROJECT_SINGLETON_POLICY_ENFORCE."
  }
}

variable "gke_enable_identity_service" {
  description = "Whether to enable GKE Identity Service."
  type        = bool
  default     = false
}

variable "gke_enable_intranode_visibility" {
  description = "Whether to enable intra-node visibility."
  type        = bool
  default     = false
}

variable "gke_node_enable_secure_boot" {
  description = "Whether to enable Secure Boot on GKE nodes."
  type        = bool
  default     = false
}

variable "gke_node_enable_integrity_monitoring" {
  description = "Whether to enable integrity monitoring on GKE nodes."
  type        = bool
  default     = true
}

variable "gke_node_auto_repair" {
  description = "Whether to enable automatic repair for GKE node pools."
  type        = bool
  default     = true
}

variable "gke_node_auto_upgrade" {
  description = "Whether to enable automatic upgrades for GKE node pools. Opt in when selecting a release channel; upgrades can affect workloads."
  type        = bool
  default     = false
}

variable "enable_direct_mig_resize" {
  description = "Enable direct GKE-managed MIG resize permissions for maintenance_sa. Required for node group scale operations."
  type        = bool
  default     = true
}

variable "enable_resource_manager_tags" {
  description = "Enable Resource Manager tags for BYOC-I resources and use tag-scoped booter self-delete permissions."
  type        = bool
  default     = true
}

variable "vendor_tag_key_id" {
  description = "Optional pre-created Resource Manager tag key ID, for example tagKeys/123. Leave empty to let Terraform create a per-dataplane tag key."
  type        = string
  default     = ""

  validation {
    condition     = var.vendor_tag_key_id == "" || can(regex("^tagKeys/[0-9]+$", var.vendor_tag_key_id))
    error_message = "vendor_tag_key_id must be empty or use the format tagKeys/<numeric-id>."
  }
}

variable "vendor_tag_value_id" {
  description = "Optional pre-created Resource Manager tag value ID, for example tagValues/456. Leave empty to let Terraform create a per-dataplane booter tag value."
  type        = string
  default     = ""

  validation {
    condition     = var.vendor_tag_value_id == "" || can(regex("^tagValues/[0-9]+$", var.vendor_tag_value_id))
    error_message = "vendor_tag_value_id must be empty or use the format tagValues/<numeric-id>."
  }
}

variable "bucket_force_destroy" {
  description = "Whether to force destroy non-empty GCS buckets."
  type        = bool
  default     = false
}

variable "enable_gcs_kms" {
  description = "Enable Cloud KMS customer-managed encryption key for the GCS bucket."
  type        = bool
  default     = false
}

variable "gcs_kms_key_name" {
  description = "Existing Cloud KMS key resource name used as the default GCS bucket encryption key. Leave empty to let Terraform create one when enable_gcs_kms is true."
  type        = string
  default     = ""
}

variable "grant_gcs_kms_key_iam" {
  description = "Whether Terraform should grant the Cloud Storage service agent roles/cloudkms.cryptoKeyEncrypterDecrypter on an existing gcs_kms_key_name. Terraform-created keys are always granted."
  type        = bool
  default     = true
}

variable "enable_gke_secrets_encryption" {
  description = "Enable GKE application-layer encryption for Kubernetes Secrets stored in etcd."
  type        = bool
  default     = false
}

variable "gke_secrets_kms_key_name" {
  description = "Existing Cloud KMS key for GKE application-layer Secrets encryption. Leave empty to let Terraform create a key in the GKE region."
  type        = string
  default     = ""

  validation {
    condition     = var.gke_secrets_kms_key_name == "" || can(regex("^projects/[^/]+/locations/[^/]+/keyRings/[^/]+/cryptoKeys/[^/]+$", var.gke_secrets_kms_key_name))
    error_message = "gke_secrets_kms_key_name must be empty or a full Cloud KMS crypto key resource name."
  }
}

variable "grant_gke_secrets_kms_key_iam" {
  description = "Whether Terraform grants the GKE service agent roles/cloudkms.cryptoKeyEncrypterDecrypter on an existing gke_secrets_kms_key_name. Terraform-created keys are always granted."
  type        = bool
  default     = true
}

variable "gke_node_group_local_ssd_counts" {
  description = "Override Local SSD counts for BYOC-I node groups. Defaults are search=4 and tiered=8. Set a group to 0 when Local SSD is forbidden (for example gcp.restrictNonCmekServices)."
  type        = map(number)
  default     = {}
}

variable "labels" {
  description = "Labels applied to supported GCP resources."
  type        = map(string)
  default     = {}
}

variable "enable_pd_kms" {
  description = "Enable shared CMEK for PVC Persistent Disks and the booter boot disk."
  type        = bool
  default     = false
}

variable "enable_gke_node_boot_disk_kms" {
  description = "Enable CMEK for GKE node boot disks independently. Null preserves the PR #177 shared PD key behavior; false disables GKE boot disk CMEK; true uses the dedicated configuration."
  type        = bool
  default     = null
}

variable "gke_node_boot_disk_kms_key_name" {
  description = "Existing regional Cloud KMS key used only for GKE node boot disks. Empty creates a dedicated key when enable_gke_node_boot_disk_kms is true."
  type        = string
  default     = ""

  validation {
    condition     = var.gke_node_boot_disk_kms_key_name == "" || can(regex("^projects/[^/]+/locations/[^/]+/keyRings/[^/]+/cryptoKeys/[^/]+$", var.gke_node_boot_disk_kms_key_name))
    error_message = "gke_node_boot_disk_kms_key_name must be empty or a full Cloud KMS crypto key resource name."
  }
}

variable "grant_gke_node_boot_disk_kms_key_iam" {
  description = "Grant the Compute Engine service agent access to the GKE node boot disk key. Created keys are always granted."
  type        = bool
  default     = true
}

variable "gke_node_boot_disk_kms_protection_level" {
  description = "Protection level for a newly created GKE node boot disk key only. Existing keys are reused unchanged."
  type        = string
  default     = "SOFTWARE"

  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.gke_node_boot_disk_kms_protection_level)
    error_message = "Protection level must be SOFTWARE or HSM."
  }
}

variable "pd_kms_key_name" {
  description = "Existing regional Cloud KMS crypto key for new PVCs and the booter boot disk. Empty creates one shared disk key."
  type        = string
  default     = ""
}

variable "grant_pd_kms_key_iam" {
  description = "Grant the Compute Engine service agent access to an existing PD key. Created keys are always granted."
  type        = bool
  default     = true
}

variable "enable_project_services" {
  description = "Whether Terraform enables the required GCP APIs. Set false when APIs are enabled and managed externally."
  type        = bool
  default     = true
}

variable "gcs_kms_protection_level" {
  description = "Protection level for newly created keys only. Existing keys are reused unchanged."
  type        = string
  default     = "SOFTWARE"
  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.gcs_kms_protection_level)
    error_message = "Protection level must be SOFTWARE or HSM."
  }
}

variable "pd_kms_protection_level" {
  description = "Protection level for newly created keys only. Existing keys are reused unchanged."
  type        = string
  default     = "SOFTWARE"
  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.pd_kms_protection_level)
    error_message = "Protection level must be SOFTWARE or HSM."
  }
}

variable "gke_secrets_kms_protection_level" {
  description = "Protection level for newly created keys only. Existing keys are reused unchanged."
  type        = string
  default     = "SOFTWARE"
  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.gke_secrets_kms_protection_level)
    error_message = "Protection level must be SOFTWARE or HSM."
  }
}

variable "gke_node_group_disk_overrides" {
  description = "Per-pool boot disk overrides. Unspecified pools retain existing disk defaults."
  type = map(object({
    disk_size_gb           = number
    disk_type              = string
    provisioned_iops       = optional(number)
    provisioned_throughput = optional(number)
  }))
  default = {}
  validation {
    condition     = alltrue([for name, disk in var.gke_node_group_disk_overrides : contains(["core", "fundamental", "search", "tiered", "index"], name) && disk.disk_size_gb >= 100 && floor(disk.disk_size_gb) == disk.disk_size_gb && contains(["pd-standard", "pd-balanced", "pd-ssd", "hyperdisk-balanced"], disk.disk_type)])
    error_message = "Use a valid pool, an integer size >= 100 GiB, and pd-standard, pd-balanced, pd-ssd or hyperdisk-balanced."
  }
  validation {
    condition = alltrue([for disk in var.gke_node_group_disk_overrides :
      (disk.provisioned_iops == null && disk.provisioned_throughput == null) || disk.disk_type == "hyperdisk-balanced"
    ])
    error_message = "Provisioned IOPS/throughput require hyperdisk-balanced."
  }
  validation {
    condition = alltrue([for disk in var.gke_node_group_disk_overrides :
      (disk.provisioned_iops == null ? true : disk.provisioned_iops > 0 && floor(disk.provisioned_iops) == disk.provisioned_iops) &&
      (disk.provisioned_throughput == null ? true : disk.provisioned_throughput > 0 && floor(disk.provisioned_throughput) == disk.provisioned_throughput)
    ])
    error_message = "Provisioned IOPS and throughput (MiB/s) must be positive integers when specified."
  }

}
variable "enable_cse" {
  type        = bool
  default     = false
  description = "Provision and register Milvus CMEK. Separate from GCS/PD encryption; clusters must still opt in."
}

variable "gcp_cse_key_name" {
  type        = string
  default     = ""
  description = "Existing regional CryptoKey resource name. Empty creates one."
}

variable "cse_key_protection_level" {
  type    = string
  default = "SOFTWARE"
  validation {
    condition     = contains(["SOFTWARE", "HSM"], var.cse_key_protection_level)
    error_message = "Choose SOFTWARE or HSM."
  }
}
