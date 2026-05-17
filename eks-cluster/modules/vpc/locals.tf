locals {
  az_count = length(var.availability_zones)

  kubernetes_tags = {
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }
}
