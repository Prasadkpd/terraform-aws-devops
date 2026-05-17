# -----------------------------------------------------------------------------
# AWS / provider
# -----------------------------------------------------------------------------

variable "aws_profile" {
  description = "AWS CLI profile used for authentication."
  type        = string
  default     = "default"
}

variable "aws_region" {
  description = "AWS region where resources are created."
  type        = string
  default     = "us-east-1"
}

# -----------------------------------------------------------------------------
# Project metadata (tagging & naming)
# -----------------------------------------------------------------------------

variable "project_name" {
  description = "Project identifier used in names and tags."
  type        = string
  default     = "ec2-demo"
}

variable "environment" {
  description = "Deployment environment (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging, or prod."
  }
}

variable "additional_tags" {
  description = "Extra tags merged into all resources."
  type        = map(string)
  default     = {}
}

# -----------------------------------------------------------------------------
# Compute
# -----------------------------------------------------------------------------

variable "instance_name" {
  description = "EC2 Name tag. Defaults to {project_name}-{environment}."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "ami_id" {
  description = "Optional AMI override. When null, latest Amazon Linux 2023 is used."
  type        = string
  default     = null
}

variable "associate_public_ip" {
  description = "Assign a public IPv4 address to the instance."
  type        = bool
  default     = true
}

# -----------------------------------------------------------------------------
# Network (optional overrides; default VPC is used when null)
# -----------------------------------------------------------------------------

variable "vpc_id" {
  description = "Target VPC ID. When null, the account default VPC is used."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "Target subnet ID. When null, the first subnet in the VPC is used."
  type        = string
  default     = null
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed inbound on SSH (TCP/22)."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid CIDR block."
  }
}

# -----------------------------------------------------------------------------
# SSH key material
# -----------------------------------------------------------------------------

variable "private_key_filename" {
  description = "PEM filename written under secrets/."
  type        = string
  default     = "ec2-demo.pem"
}

variable "ssh_user" {
  description = "Default SSH user for the AMI (ec2-user on Amazon Linux)."
  type        = string
  default     = "ec2-user"
}
