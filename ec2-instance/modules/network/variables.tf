variable "name_prefix" {
  description = "Prefix for resource names (security group, etc.)."
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed inbound on TCP/22."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the security group. When null, the account default VPC is used."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "Subnet for the instance. When null, the first subnet in the chosen VPC is used."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to created network resources."
  type        = map(string)
  default     = {}
}
