terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket         = "devops-demo-terraform-eks-state-bucket-pl"
    key            = "terraform-eks-cluster/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-eks-state-lock-pl"
    encrypt        = true
  }
}
