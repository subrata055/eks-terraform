# Terraform variables file
# Customize these values as needed

aws_region         = "us-east-1"
cluster_name       = "test_eks_cluster"
vpc_name          = "test_vpc"
kubernetes_version = "1.30"
node_group_name   = "node_group_1"
key_pair_name     = "eks-terraform"
instance_type     = "t2.medium"
desired_capacity  = 2
max_capacity      = 3
min_capacity      = 1