# Main configuration file that brings everything together

# Local values
locals {
  common_tags = {
    Environment = "test"
    Project     = "eks-terraform"
    Owner       = "terraform"
  }
}

# Apply common tags to all resources
resource "aws_default_tags" "default" {
  tags = local.common_tags
}