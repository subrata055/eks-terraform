variable "name" { type = string }
variable "version_number" { type = string }
variable "role" { type = string }
variable "subnets" { type = list(string) }

resource "aws_kms_key" "cluster" {
  description         = "EKS envelope encryption for ${var.name}"
  enable_key_rotation = true
}
resource "aws_eks_cluster" "this" {
  encryption_config {
    resources = ["secrets"]
    provider { key_arn = aws_kms_key.cluster.arn }
  }
  name                      = var.name
  role_arn                  = var.role
  version                   = var.version_number
  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  vpc_config {
    subnet_ids              = var.subnets
    endpoint_private_access = true
    endpoint_public_access  = false
  }
}
output "name" { value = aws_eks_cluster.this.name }
output "endpoint" { value = aws_eks_cluster.this.endpoint }
