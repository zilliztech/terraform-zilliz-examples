# AWS BYOC VPC

When `enable_private_link` is true, pass the full regional service name as `endpoint_service_name`. The [standard example](../../../examples/aws-project-byoc-standard) retrieves it from the Zilliz Cloud API. The [manual example](../../../examples/aws-project-byoc-manual) accepts it as an input.

Leave `endpoint_service_name` unset when PrivateLink is disabled.
