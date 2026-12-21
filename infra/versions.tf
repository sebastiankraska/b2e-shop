# Everything the shop and the KI demo need on AWS and GitHub. How to use it: README.md.
# The shop runs on SQLite, so there is no database server.

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.75.0"
    }
    github = {
      source  = "integrations/github"
      version = "= 6.13.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "= 3.9.1"
    }
  }
}

# Every resource carries the project tag, so Cost Explorer can tell it from other projects.
locals {
  name = "nordfunk-shop"
  tags = { Project = local.name }
}

provider "aws" {
  region = "eu-central-1"
  default_tags { tags = local.tags }
}

# Budgets and CloudFront certificates live in us-east-1. The instance stays in Frankfurt.
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
  default_tags { tags = local.tags }
}

# Reads GITHUB_TOKEN.
provider "github" {
  owner = var.github_owner
}

data "aws_caller_identity" "current" {}
