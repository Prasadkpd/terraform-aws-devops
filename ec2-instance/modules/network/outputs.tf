output "vpc_id" {
  description = "VPC ID used by the workload."
  value       = local.vpc_id
}

output "subnet_id" {
  description = "Subnet ID selected for the instance."
  value       = local.subnet_id
}

output "security_group_id" {
  description = "Security group allowing SSH."
  value       = aws_security_group.ssh.id
}
