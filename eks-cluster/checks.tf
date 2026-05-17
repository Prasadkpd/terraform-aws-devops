check "network_alignment" {
  assert {
    condition = (
      length(var.availability_zones) == length(var.private_subnet_cidrs) &&
      length(var.availability_zones) == length(var.public_subnet_cidrs)
    )
    error_message = "availability_zones, private_subnet_cidrs, and public_subnet_cidrs must have the same length."
  }
}
