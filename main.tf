# Main configuration file that brings everything together

# Local values for common tags
locals {
  common_tags = {
    Environment = "test"
    Project     = "eks-terraform"
    Owner       = "terraform"
  }
}