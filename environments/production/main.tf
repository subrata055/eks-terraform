terraform {
  required_version = ">= 1.10, < 2.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
variable "region" {
  type    = string
  default = "us-east-1"
}
provider "aws" {
  region = var.region
  default_tags { tags = { Environment = "production", ManagedBy = "Terraform" } }
}
locals { name = "sikdar-production" }
module "network" {
  source       = "../../modules/vpc"
  cluster_name = local.name
  vpc_name     = local.name
}
module "roles" {
  source       = "../../modules/iam"
  cluster_name = local.name
}
module "cluster" {
  source         = "../../modules/eks"
  name           = local.name
  version_number = "1.35"
  role           = module.roles.control
  subnets        = module.network.private
  depends_on     = [module.roles, module.network]
}
module "nodes" {
  source     = "../../modules/node-groups"
  cluster    = module.cluster.name
  role       = module.roles.worker
  subnets    = module.network.private
  capacity   = "ON_DEMAND"
  desired    = 3
  depends_on = [module.roles]
}
output "cluster_name" { value = module.cluster.name }
output "endpoint" { value = module.cluster.endpoint }
output "node_status" { value = module.nodes.status }
output "vpc_id" { value = module.network.id }
