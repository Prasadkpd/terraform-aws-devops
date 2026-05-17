locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "terraform"
    },
    var.additional_tags,
  )

  instance_name     = coalesce(var.instance_name, local.name_prefix)
  private_key_path  = abspath("${path.module}/secrets/${var.private_key_filename}")
  key_pair_name     = "${local.name_prefix}-key"
}
