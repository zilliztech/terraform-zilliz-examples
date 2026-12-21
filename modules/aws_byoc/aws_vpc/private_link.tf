data "aws_caller_identity" "current" {}

resource "aws_vpc_endpoint" "byoc_endpoint" {
  count = var.enable_private_link ? 1 : 0

  vpc_id              = module.vpc.vpc_id
  service_name        = trimspace(var.endpoint_service_name)
  vpc_endpoint_type   = "Interface"
  subnet_ids          = module.vpc.private_subnets
  security_group_ids  = [aws_security_group.zilliz_byoc_sg.id]
  private_dns_enabled = true

  lifecycle {
    precondition {
      condition     = try(trimspace(var.endpoint_service_name), "") != ""
      error_message = "Provide endpoint_service_name when PrivateLink is enabled."
    }
  }

  tags = {
    Name   = "zilliz-byoc-${var.name}-endpoint"
    Vendor = "zilliz-byoc"
    Caller = data.aws_caller_identity.current.arn
  }
}
