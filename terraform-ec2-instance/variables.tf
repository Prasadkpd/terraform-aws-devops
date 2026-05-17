variable "aws_profile" {
  description = "AWS CLI profile used for authentication."
  type        = string
  default     = "default"
}

variable "aws_region" {
  description = "AWS region where the EC2 instance is created."
  type        = string
  default     = "us-east-1"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance (Amazon Linux 2023 in us-east-1 by default)."
  type        = string
  default     = "ami-091138d0f0d41ff90"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "instance_name" {
  description = "Value for the Name tag on the instance."
  type        = string
  default     = "terraform-ec2-demo"
}
