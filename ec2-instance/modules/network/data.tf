data "aws_vpc" "selected" {
  count = var.vpc_id == null ? 1 : 0

  default = true
}

data "aws_vpc" "by_id" {
  count = var.vpc_id != null ? 1 : 0

  id = var.vpc_id
}

data "aws_subnets" "in_vpc" {
  filter {
    name   = "vpc-id"
    values = [local.vpc_id]
  }
}

locals {
  vpc_id = var.vpc_id != null ? var.vpc_id : data.aws_vpc.selected[0].id

  subnet_id = coalesce(var.subnet_id, data.aws_subnets.in_vpc.ids[0])
}
