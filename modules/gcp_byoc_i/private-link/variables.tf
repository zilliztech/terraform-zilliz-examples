variable "prefix_name" {
  description = "Name prefix for PSC resources."
  type        = string
}

variable "gcp_region" {
  description = "GCP region."
  type        = string
}

variable "gcp_project_id" {
  description = "Service project where the PSC endpoint resources are created."
  type        = string
}

variable "network_project_id" {
  description = "Project that owns the VPC. Private DNS is created in this project so it can bind to the VPC in both regular and Shared VPC modes."
  type        = string
}

variable "vpc_self_link" {
  description = "Full VPC self link."
  type        = string
}

variable "subnet_self_link" {
  description = "Full primary subnet self link."
  type        = string
}

variable "service_attachment_id" {
  description = "Full Zilliz Cloud PSC service attachment ID for this region."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.service_attachment_id) != ""
    error_message = "Provide a non-empty service_attachment_id. Check the regional endpoint service or set gcp_psc_service_attachment_id in the BYOC-I example."
  }
}

variable "enable_private_dns" {
  description = "Whether to create Cloud DNS private records for PSC service hosts."
  type        = bool
  default     = true
}

variable "private_dns_zone_name" {
  description = "Optional Cloud DNS managed zone name for PSC private records."
  type        = string
  default     = ""
}

variable "private_dns_domain" {
  description = "Cloud DNS private zone DNS name for PSC service hosts."
  type        = string
  default     = ""
}

variable "private_dns_record_names" {
  description = "PSC private DNS A record FQDNs that resolve to the PSC endpoint IP."
  type        = list(string)
  default     = []
}
