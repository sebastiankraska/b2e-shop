# GitHub deploys without a stored key. Each run shows AWS a token signed by GitHub,
# and AWS answers with credentials that end after an hour.

data "github_repository" "shop" {
  full_name = "${var.github_owner}/${var.github_repository}"
}

data "github_user" "owner" {
  username = var.github_owner
}

locals {
  # Repositories created after 15 July 2026 carry their ids in the subject, so nobody
  # can take over the name of a deleted repository and deploy here.
  # https://docs.github.com/en/actions/reference/security/oidc
  github_subject = join("/", [
    "repo:${var.github_owner}@${data.github_user.owner.id}",
    "${var.github_repository}@${data.github_repository.shop.repo_id}:environment:production",
  ])
}

# An account holds one provider per address, and the account may already have it for other
# repositories. So the shop only reads it. README.md says how to create it once.
data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "assume_github" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [local.github_subject]
    }
  }
}

resource "aws_iam_role" "deploy" {
  name                 = "${local.name}-deploy"
  description          = "GitHub Actions pushes one image and starts one fixed script."
  assume_role_policy   = data.aws_iam_policy_document.assume_github.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "deploy" {
  statement {
    sid       = "SignInToRegistry"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "PushShopImage"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:DescribeImages",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [aws_ecr_repository.shop.arn]
  }

  # The script is part of this configuration. GitHub chooses the image, not the commands.
  statement {
    sid       = "StartDeployScript"
    actions   = ["ssm:SendCommand"]
    resources = [aws_ssm_document.deploy.arn, aws_instance.shop.arn]
  }

  # AWS cannot limit this action to one command.
  statement {
    sid       = "ReadDeployResult"
    actions   = ["ssm:GetCommandInvocation"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "shop-deploy"
  role   = aws_iam_role.deploy.id
  policy = data.aws_iam_policy_document.deploy.json
}

resource "github_repository_environment" "production" {
  repository  = data.github_repository.shop.name
  environment = "production"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "branch" {
  repository     = data.github_repository.shop.name
  environment    = github_repository_environment.production.environment
  branch_pattern = var.github_branch
}

# Names, not secrets. They are useless without the token above.
resource "github_actions_environment_variable" "deploy" {
  for_each = {
    DEPLOY_DOCUMENT = aws_ssm_document.deploy.name
    SHOP_HOST       = var.hostname
  }

  repository    = data.github_repository.shop.name
  environment   = github_repository_environment.production.environment
  variable_name = each.key
  value         = each.value
}

# Not secret, but the account and instance ids are nobody's business. GitHub prints variables
# in a public repository's logs and masks secrets.
resource "github_actions_environment_secret" "deploy" {
  for_each = {
    AWS_DEPLOY_ROLE     = aws_iam_role.deploy.arn
    DEPLOY_INSTANCE     = aws_instance.shop.id
    REGISTRY_REPOSITORY = aws_ecr_repository.shop.repository_url
  }

  repository  = data.github_repository.shop.name
  environment = github_repository_environment.production.environment
  secret_name = each.key
  value       = each.value
}
