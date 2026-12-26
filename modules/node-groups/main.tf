variable "cluster" { type = string }
variable "role" { type = string }
variable "subnets" { type = list(string) }
variable "capacity" { type = string }
variable "desired" { type = number }

resource "aws_eks_node_group" "workers" {
  cluster_name    = var.cluster
  node_group_name = "workers"
  node_role_arn   = var.role
  subnet_ids      = var.subnets
  capacity_type   = var.capacity
  instance_types  = ["m5.large", "m6i.large", "m5a.large"]
  ami_type        = "AL2023_x86_64_STANDARD"
  scaling_config {
    desired_size = var.desired
    min_size     = var.desired
    max_size     = var.desired + 2
  }
  update_config { max_unavailable = 1 }
}
resource "aws_eks_addon" "core" {
  for_each     = toset(["vpc-cni", "kube-proxy", "coredns"])
  cluster_name = var.cluster
  addon_name   = each.key
  depends_on   = [aws_eks_node_group.workers]
}
output "status" { value = aws_eks_node_group.workers.status }
