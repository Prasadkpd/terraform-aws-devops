output "instance_id" {
  description = "EC2 instance ID."
  value       = module.ec2.instance_id
}

output "public_ip" {
  description = "Public IPv4 address for SSH."
  value       = module.ec2.public_ip
}

output "private_ip" {
  description = "Private IPv4 address."
  value       = module.ec2.private_ip
}

output "availability_zone" {
  description = "Availability zone of the instance."
  value       = module.ec2.availability_zone
}

output "ami_id" {
  description = "AMI ID used by the instance."
  value       = module.ec2.ami_id
}

output "vpc_id" {
  description = "VPC ID for the workload."
  value       = module.network.vpc_id
}

output "subnet_id" {
  description = "Subnet ID for the instance."
  value       = module.network.subnet_id
}

output "security_group_id" {
  description = "SSH security group ID."
  value       = module.network.security_group_id
}

output "key_pair_name" {
  description = "AWS key pair name."
  value       = module.ssh_key.key_pair_name
}

output "private_key_path" {
  description = "Path to the generated SSH private key."
  value       = module.ssh_key.private_key_path
}

output "ssh_command" {
  description = "Example SSH command."
  value       = "ssh -i ${module.ssh_key.private_key_path} ${var.ssh_user}@${module.ec2.public_ip}"
}
