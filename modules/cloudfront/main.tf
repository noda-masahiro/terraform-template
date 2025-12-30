// CloudFront Origin Access Control
resource "aws_cloudfront_origin_access_control" "this" {
  name                              = var.s3_bucket_regional_domain_name
  description                       = "CDN OAC Policy"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "this" {
  origin {
    domain_name              = var.s3_bucket_regional_domain_name
    origin_id                = var.s3_bucket_id
    origin_access_control_id = aws_cloudfront_origin_access_control.this.id
  }

  enabled         = true
  is_ipv6_enabled = true
  http_version    = "http2"
  comment         = "sample project ${var.env} backend CloudFront Distribution"

  aliases = ["${var.cdn_host_name}.${var.route53_zone_name}"]

  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = var.s3_bucket_id
    viewer_protocol_policy = "allow-all"
    cache_policy_id        = "dummy-cache-policy-id" // Replace with actual Cache Policy ID
  }

  dynamic "ordered_cache_behavior" {
    for_each = var.ordered_cache_behaviors
    content {
      path_pattern           = ordered_cache_behavior.value.path_pattern
      allowed_methods        = ordered_cache_behavior.value.allowed_methods
      cached_methods         = ordered_cache_behavior.value.cached_methods
      target_origin_id       = var.s3_bucket_id
      viewer_protocol_policy = ordered_cache_behavior.value.viewer_protocol_policy
      cache_policy_id        = ordered_cache_behavior.value.cache_policy_id
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.acm_certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }

  tags = var.tags
}
