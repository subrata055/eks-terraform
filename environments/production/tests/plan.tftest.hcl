mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["us-east-1a", "us-east-1b"] }
  }
}
run "isolated_plan" {
  command = plan
  assert {
    condition     = module.cluster.name == "sikdar-production"
    error_message = "Unexpected environment"
  }
}
