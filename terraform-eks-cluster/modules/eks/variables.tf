variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS control plane."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID (reserved for future security group or endpoint configuration)."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for the EKS control plane and node groups."
  type        = list(string)
}

variable "node_groups" {
  description = "EKS managed node group configurations."
  type = map(object({
    instance_types = list(string)
    capacity_type  = string
    scaling_config = object({
      desired_size = number
      max_size     = number
      min_size     = number
    })
  }))
}
