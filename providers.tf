provider "aws" {
  region = var.aws_region

  # Tags every resource that supports tags, so you don't repeat them everywhere
  default_tags {
    tags = local.common_tags
  }
}