resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, local.kubernetes_tags, {
    Name = "${var.cluster_name}-vpc"
  })
}
