provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "OpenVPN-Split-Tunnel"
      ManagedBy = "Terraform"
    }
  }
}
