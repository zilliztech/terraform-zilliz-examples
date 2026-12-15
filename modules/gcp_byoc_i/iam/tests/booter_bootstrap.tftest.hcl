mock_provider "google" {}

variables {
  gcp_project_id               = "test-project"
  prefix_name                  = "test"
  gke_location                 = "us-central1"
  gke_cluster_name             = "test-cluster"
  storage_bucket_name          = "test-bucket"
  booter_instance_name         = "test-booter"
  booter_zone                  = "us-central1-a"
  enable_resource_manager_tags = false
}

run "booter_can_list_nodes_for_readiness" {
  command = plan

  assert {
    condition     = contains(google_project_iam_custom_role.booter_kubernetes_bootstrap[0].permissions, "container.nodes.list")
    error_message = "The booter needs container.nodes.list to check GKE node readiness."
  }
}
