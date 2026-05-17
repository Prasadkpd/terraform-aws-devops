resource "aws_kms_key" "state" {
  count = var.enable_kms_encryption ? 1 : 0

  description             = "Encrypts Terraform remote state for ${var.organization_name}"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = merge(local.common_tags, {
    Name = "${var.organization_name}-terraform-state"
  })
}

resource "aws_kms_alias" "state" {
  count = var.enable_kms_encryption ? 1 : 0

  name          = "alias/${var.organization_name}-terraform-state"
  target_key_id = aws_kms_key.state[0].key_id
}
