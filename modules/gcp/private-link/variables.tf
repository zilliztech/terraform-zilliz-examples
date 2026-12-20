variable "gcp_project_id" {
  description = "The ID of the Google Cloud Platform project."
  type        = string
  nullable    = false
}

variable "gcp_region" {
  description = "The GCP region of the Google Cloud Platform project."
  type        = string
  nullable    = false
}

variable "gcp_vpc_name" {
  description = "The VPC name of the Google Cloud Platform project."
  type        = string
  nullable    = false
}

variable "service_subnet_name" {
  description = "The name of the service subnet."
  type        = string
  nullable    = false
}

variable "service_attachment_id" {
  description = "Full Zilliz Cloud PSC service attachment ID for this region."
  type        = string
  nullable    = false

  validation {
    condition     = trimspace(var.service_attachment_id) != ""
    error_message = "Provide a non-empty service_attachment_id. In the manual example, set gcp_psc_service_attachment_id or disable Private Service Connect."
  }
}

variable "prefix_name" {
  description = "The prefix name of the resource."
  type        = string
  nullable    = false
}

