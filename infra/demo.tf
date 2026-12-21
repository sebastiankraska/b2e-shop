# The KI demo is a static page that replays a recording. Its files go as they are into a
# private bucket, and CloudFront serves them behind the same preview gate as the shop.

locals {
  demo_files = {
    "index.html"  = "text/html; charset=utf-8"
    "demo.css"    = "text/css; charset=utf-8"
    "demo.js"     = "text/javascript; charset=utf-8"
    "aufnahme.js" = "text/javascript; charset=utf-8"
    "icon.svg"    = "image/svg+xml"
    "icon.png"    = "image/png"
  }
}

resource "aws_s3_bucket" "demo" {
  bucket        = "${local.name}-ki-demo-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "demo" {
  for_each = local.demo_files

  bucket        = aws_s3_bucket.demo.id
  key           = each.key
  source        = "${var.demo_path}/${each.key}"
  source_hash   = filemd5("${var.demo_path}/${each.key}")
  content_type  = each.value
  cache_control = "no-cache"
}

# The links to the intro page, the shop and the code. Written here, so that no address is in the demo's repository.
resource "aws_s3_object" "demo_links" {
  bucket        = aws_s3_bucket.demo.id
  key           = "links.js"
  content_type  = "text/javascript; charset=utf-8"
  cache_control = "no-cache"
  content = "globalThis.LINKS = ${jsonencode({
    "Worum es geht" = "https://${var.intro_hostname}"
    "Shop"          = "https://${var.hostname}"
    "Code"          = "https://github.com/${var.github_owner}/b2e-ai"
  })}\n"
}

resource "aws_cloudfront_origin_access_control" "demo" {
  name                              = "${local.name}-ki-demo"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Only our distribution may read the bucket.
data "aws_iam_policy_document" "demo" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.demo.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.demo.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "demo" {
  bucket = aws_s3_bucket.demo.id
  policy = data.aws_iam_policy_document.demo.json
}

resource "aws_cloudfront_function" "demo" {
  name    = "${local.name}-ki-demo"
  runtime = "cloudfront-js-2.0"
  comment = "The preview gate."
  publish = true
  code    = join("\n", [local.gate_js, "function handler(event) { return gate(event.request) || event.request; }"])
}

data "aws_cloudfront_cache_policy" "optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_distribution" "demo" {
  enabled             = true
  comment             = "KI demo of the Nordfunk-Shop"
  aliases             = [var.demo_hostname]
  default_root_object = "index.html"
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  price_class         = "PriceClass_100"

  origin {
    origin_id                = "bucket"
    domain_name              = aws_s3_bucket.demo.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.demo.id
  }

  default_cache_behavior {
    target_origin_id       = "bucket"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = data.aws_cloudfront_cache_policy.optimized.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.demo.arn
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

resource "aws_route53_record" "demo" {
  for_each = toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.site.zone_id
  name    = var.demo_hostname
  type    = each.key

  alias {
    name                   = aws_cloudfront_distribution.demo.domain_name
    zone_id                = aws_cloudfront_distribution.demo.hosted_zone_id
    evaluate_target_health = false
  }
}
