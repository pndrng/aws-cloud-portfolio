# Route 53 hosted zone. After creating it, copy the four name servers
# (output "route53_name_servers") into Wix: Domains > Advanced > Change name servers.
resource "aws_route53_zone" "main" {
  name    = var.domain_name
  comment = "Managed by Terraform (${var.github_repo})"
}

# TLS certificate for the apex and www, validated through DNS.
resource "aws_acm_certificate" "site" {
  provider                  = aws.us_east_1
  domain_name               = var.domain_name
  subject_alternative_names = ["www.${var.domain_name}"]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.site.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  zone_id         = aws_route53_zone.main.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 300
  allow_overwrite = true
}

# Waits until ACM sees the validation records. This only succeeds after
# Wix points the domain at the Route 53 name servers (see README, step 3).
resource "aws_acm_certificate_validation" "site" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.site.arn
  validation_record_fqdns = [for r in aws_route53_record.cert_validation : r.fqdn]
}

# Apex and www both point at CloudFront (IPv4 and IPv6).
locals {
  site_hostnames = toset([var.domain_name, "www.${var.domain_name}"])
}

resource "aws_route53_record" "site_a" {
  for_each = local.site_hostnames
  zone_id  = aws_route53_zone.main.zone_id
  name     = each.value
  type     = "A"

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "site_aaaa" {
  for_each = local.site_hostnames
  zone_id  = aws_route53_zone.main.zone_id
  name     = each.value
  type     = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.site.domain_name
    zone_id                = aws_cloudfront_distribution.site.hosted_zone_id
    evaluate_target_health = false
  }
}
