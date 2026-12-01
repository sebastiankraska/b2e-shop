# Visitors reach CloudFront: the shop through one distribution, the KI demo (demo.tf) and
# the intro page (intro.tf) through one each. The shop's distribution asks the host on port 80, which only
# CloudFront may reach (network.tf), and adds a header only it knows, so another
# CloudFront customer cannot borrow the door. DNS stays in the existing Route 53 zone;
# this only adds our own records to it.

data "aws_route53_zone" "site" {
  name         = var.route53_zone
  private_zone = false
}

# CloudFront takes certificates only from us-east-1. One holds all three names.
resource "aws_acm_certificate" "sites" {
  provider                  = aws.us_east_1
  domain_name               = var.hostname
  subject_alternative_names = [var.demo_hostname, var.intro_hostname]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate" {
  for_each = {
    for option in aws_acm_certificate.sites.domain_validation_options : option.domain_name => option
  }

  zone_id = data.aws_route53_zone.site.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "sites" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.sites.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate : record.fqdn]
}

# CloudFront needs the value itself, so it lands in the state file.
resource "random_password" "origin" {
  length  = 48
  special = false
}

# Until the owner shares the sites, only browsers with the preview cookie get in
# (host/gate.js). Opening preview_link once sets it. /mcp keeps its own token.
resource "random_password" "preview" {
  length  = 32
  special = false
}

locals {
  gate_js = templatefile("${path.module}/host/gate.js", {
    enabled = var.preview_gate
    secret  = random_password.preview.result
  })
}

resource "aws_cloudfront_function" "shop" {
  name    = "${local.name}-shop"
  runtime = "cloudfront-js-2.0"
  comment = "The preview gate, and away with paths only scanners ask for."
  publish = true
  code    = join("\n", [local.gate_js, file("${path.module}/host/scanners.js")])
}

# The shop's Cache-Control decides: fingerprinted assets stay a year, pages are not cached.
# Every cookie is part of the key, so only guests without any cookie would share a page.
resource "aws_cloudfront_cache_policy" "shop" {
  name        = local.name
  comment     = "Follows the shop's Cache-Control. Cookies split the cache."
  default_ttl = 0
  min_ttl     = 0
  max_ttl     = 31536000

  parameters_in_cache_key_and_forwarded_to_origin {
    enable_accept_encoding_brotli = true
    enable_accept_encoding_gzip   = true

    cookies_config {
      cookie_behavior = "all"
    }

    headers_config {
      header_behavior = "none"
    }

    query_strings_config {
      query_string_behavior = "all"
    }
  }
}

# Everything the visitor sent, plus CloudFront-Viewer-Address, which tells the shop who is asking.
data "aws_cloudfront_origin_request_policy" "all_viewer" {
  name = "Managed-AllViewerAndCloudFrontHeaders-2022-06"
}

resource "aws_cloudfront_distribution" "shop" {
  enabled         = true
  comment         = "Nordfunk-Shop"
  aliases         = [var.hostname]
  is_ipv6_enabled = true
  http_version    = "http2and3"
  price_class     = "PriceClass_100"

  origin {
    origin_id   = "host"
    domain_name = aws_instance.shop.public_dns

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
      origin_read_timeout    = 60
    }

    custom_header {
      name  = "X-Origin-Secret"
      value = random_password.origin.result
    }
  }


  default_cache_behavior {
    target_origin_id         = "host"
    viewer_protocol_policy   = "redirect-to-https"
    allowed_methods          = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods           = ["GET", "HEAD"]
    compress                 = true
    cache_policy_id          = aws_cloudfront_cache_policy.shop.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.all_viewer.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.shop.arn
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

resource "aws_route53_record" "shop" {
  for_each = toset(["A", "AAAA"])

  zone_id = data.aws_route53_zone.site.zone_id
  name    = var.hostname
  type    = each.key

  alias {
    name                   = aws_cloudfront_distribution.shop.domain_name
    zone_id                = aws_cloudfront_distribution.shop.hosted_zone_id
    evaluate_target_health = false
  }
}
