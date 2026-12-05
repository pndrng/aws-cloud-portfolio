terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }

  # State is stored locally for now (terraform.tfstate in this folder, git-ignored).
  # Don't delete that file: Terraform uses it to know what it created.
  # Later improvement: move state to an S3 bucket with locking, e.g.
  # backend "s3" {
  #   bucket       = "<your-state-bucket>"
  #   key          = "portfolio-website/terraform.tfstate"
  #   region       = "ap-south-1"
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project    = var.project_name
      managed_by = "terraform"
      repo       = var.github_repo
    }
  }
}

# CloudFront only accepts ACM certificates from us-east-1.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"

  default_tags {
    tags = {
      project    = var.project_name
      managed_by = "terraform"
      repo       = var.github_repo
    }
  }
}
