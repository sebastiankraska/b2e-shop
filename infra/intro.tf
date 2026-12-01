# The intro page is a static site from its own repository. CloudFront serves it from a private
# bucket under its own name, behind the same preview gate as the shop. Its GitHub workflow
# uploads a build and clears the cached copies, nothing else.

resource "aws_s3_bucket" "intro" {
  bucket        = "b2e-intro-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "intro" {
  bucket                  = aws_s3_bucket.intro.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "intro" {
  bucket = aws_s3_bucket.intro.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_cloudfront_origin_access_control" "intro" {
  name                              = "b2e-intro"
  description                       = "CloudFront signs every read from the intro bucket."
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Only this distribution reads. ListBucket lets S3 answer 404 instead of 403 for a missing page.
data "aws_iam_policy_document" "intro_bucket" {
  statement {
    sid       = "CloudFrontReadsIntro"
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = [aws_s3_bucket.intro.arn, "${aws_s3_bucket.intro.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.intro.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "intro" {
  bucket     = aws_s3_bucket.intro.id
  policy     = data.aws_iam_policy_document.intro_bucket.json
  depends_on = [aws_s3_bucket_public_access_block.intro]
}

# S3 has no index documents behind an access control, so folder paths get index.html.
resource "aws_cloudfront_function" "intro_index" {
  name    = "b2e-intro-index"
  runtime = "cloudfront-js-2.0"
  comment = "The preview gate, and index.html for folder paths."
  publish = true
  code    = join("\n", [local.gate_js, file("${path.module}/host/intro_index.js")])
}

# The headers of AWS's managed SecurityHeadersPolicy, plus noindex: the page stays out of
# search engines.
resource "aws_cloudfront_response_headers_policy" "intro" {
  name    = "b2e-intro"
  comment = "Security headers and noindex for the intro page."

  security_headers_config {
    content_type_options {
      override = true
    }

    frame_options {
      frame_option = "SAMEORIGIN"
      override     = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }

    strict_transport_security {
      access_control_max_age_sec = 31536000
      override                   = true
    }
  }

  custom_headers_config {
    items {
      header   = "X-Robots-Tag"
      value    = "noindex"
      override = true
    }
  }
}

# GitHub Actions of the intro repository may upload into the bucket and clear the cache.
data "github_repository" "intro" {
  full_name = "${var.github_owner}/${var.github_intro_repository}"
}

locals {
  github_intro_subject = join("/", [
    "repo:${var.github_owner}@${data.github_user.owner.id}",
    "${var.github_intro_repository}@${data.github_repository.intro.repo_id}:environment:production",
  ])
}

data "aws_iam_policy_document" "assume_github_intro" {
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
      values   = [local.github_intro_subject]
    }
  }
}

resource "aws_iam_role" "publish_intro" {
  name                 = "b2e-intro-publish"
  description          = "GitHub Actions uploads the intro page and clears its cached copies."
  assume_role_policy   = data.aws_iam_policy_document.assume_github_intro.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "publish_intro" {
  statement {
    sid       = "ListIntro"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.intro.arn]
  }

  statement {
    sid       = "WriteIntro"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.intro.arn}/*"]
  }

  statement {
    sid       = "ClearIntroCache"
    actions   = ["cloudfront:CreateInvalidation", "cloudfront:GetInvalidation"]
    resources = [aws_cloudfront_distribution.intro.arn]
  }
}

resource "aws_iam_role_policy" "publish_intro" {
  name   = "intro-publish"
  role   = aws_iam_role.publish_intro.id
  policy = data.aws_iam_policy_document.publish_intro.json
}

resource "github_repository_environment" "intro" {
  repository  = data.github_repository.intro.name
  environment = "production"

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "intro" {
  repository     = data.github_repository.intro.name
  environment    = github_repository_environment.intro.environment
  branch_pattern = "main"
}

# Masked in the public logs, like the shop's deploy secrets.
resource "github_actions_environment_secret" "intro" {
  for_each = {
    AWS_PUBLISH_ROLE = aws_iam_role.publish_intro.arn
    TEXT_BUCKET      = aws_s3_bucket.intro.bucket
    DISTRIBUTION_ID  = aws_cloudfront_distribution.intro.id
  }

  repository  = data.github_repository.intro.name
  environment = github_repository_environment.intro.environment
  secret_name = each.key
  value       = each.value
}

# The page links to the shop and to the public code: the first shop for the long text, this
# shop for the new pages. The addresses stay out of the page's files.
resource "github_actions_environment_variable" "intro" {
  for_each = {
    SOURCE_URL      = "https://github.com/${var.github_owner}/${var.github_intro_repository}"
    SHOP_SOURCE_URL = "https://github.com/${var.github_owner}/${var.github_public_repository}"
    SHOP_URL        = "https://${var.hostname}"
    DEMO_URL        = "https://${var.demo_hostname}"
  }

  repository    = data.github_repository.intro.name
  environment   = github_repository_environment.intro.environment
  variable_name = each.key
  value         = each.value
}

resource "aws_cloudfront_distribution" "intro" {
  enabled         = true
  comment         = "Intro page of the Nordfunk-Shop"
  aliases         = [var.intro_hostname]
  is_ipv6_enabled = true
  http_version    = "http2and3"
  price_class     = "PriceClass_100"

  origin {
    origin_id                = "bucket"
    domain_name              = aws_s3_bucket.intro.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.intro.id
  }

  default_cache_behavior {
    target_origin_id           = "bucket"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.optimized.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.intro.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.intro_index.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.sites.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

resource "aws_route53_record" "intro" {
  for_each = toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.site.zone_id
  name    = var.intro_hostname
  type    = each.key

  alias {
    name                   = aws_cloudfront_distribution.intro.domain_name
    zone_id                = aws_cloudfront_distribution.intro.hosted_zone_id
    evaluate_target_health = false
  }
}
