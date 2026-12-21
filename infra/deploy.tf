resource "aws_ecr_repository" "shop" {
  name                 = local.name
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "shop" {
  repository = aws_ecr_repository.shop.name
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the last three images for a rollback."
      selection    = { tagStatus = "any", countType = "imageCountMoreThan", countNumber = 3 }
      action       = { type = "expire" }
    }]
  })
}

# Made up during apply, it never reaches the state file.
ephemeral "random_password" "secret_key_base" {
  length  = 64
  special = false
}

resource "aws_ssm_parameter" "secret_key_base" {
  name             = "/${local.name}/SECRET_KEY_BASE"
  type             = "SecureString"
  value_wo         = ephemeral.random_password.secret_key_base.result
  value_wo_version = 1
}

# CloudFront sends the same value, so this one is in the state file too (edge.tf).
resource "aws_ssm_parameter" "origin" {
  name  = "/${local.name}/ORIGIN_SECRET"
  type  = "SecureString"
  value = random_password.origin.result
}

# The only command GitHub may start. Its one input is the digest of an image in our registry.
resource "aws_ssm_document" "deploy" {
  name            = "${local.name}-deploy"
  document_type   = "Command"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Starts one image of the shop."
    parameters = {
      digest = {
        type           = "String"
        description    = "Image digest"
        allowedPattern = "^sha256:[a-f0-9]{64}$"
      }
    }
    mainSteps = [{
      action = "aws:runShellScript"
      name   = "deploy"
      inputs = {
        timeoutSeconds = "900"
        runCommand = [templatefile("${path.module}/host/deploy.sh", {
          account    = data.aws_caller_identity.current.account_id
          compose    = base64encode(file("${path.module}/../compose.production.yaml"))
          demo_url   = "https://${var.demo_hostname}"
          intro_url  = "https://${var.intro_hostname}"
          name       = local.name
          repository = aws_ecr_repository.shop.repository_url
          source_url = "https://github.com/${var.github_owner}/${var.github_public_repository}"
        })]
      }
    }]
  })
}
