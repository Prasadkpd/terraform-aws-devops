variable "vpc_cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name used for resource tagging."
  type        = string
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets."
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones for subnets."
  type        = list(string)
}
