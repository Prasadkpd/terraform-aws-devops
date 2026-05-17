variable "name" {
  description = "Name tag for the EC2 instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "ami_id" {
  description = "AMI ID. When null, latest Amazon Linux 2023 x86_64 is used."
  type        = string
  default     = null
}

variable "key_name" {
  description = "EC2 key pair name for SSH."
  type        = string
}

variable "subnet_id" {
  description = "Subnet where the instance is launched."
  type        = string
}

variable "security_group_ids" {
  description = "Security groups attached to the instance."
  type        = list(string)
}

variable "associate_public_ip" {
  description = "Assign a public IPv4 address."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to the EC2 instance."
  type        = map(string)
  default     = {}
}
