# Plans both hosting modes against mocked providers (no AWS account needed).
# Run: terraform init && terraform test

mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }
}

mock_provider "aws" {
  alias = "us_east_1"
}

mock_provider "archive" {}

# Mocks can't predict ACM's validation records, so supply fixed ones.
override_resource {
  target          = aws_acm_certificate.site
  override_during = plan
  values = {
    arn = "arn:aws:acm:us-east-1:123456789012:certificate/test"
    domain_validation_options = [
      { domain_name = "pandurangabp.in", resource_record_name = "_a.pandurangabp.in.", resource_record_type = "CNAME", resource_record_value = "_a.acm-validations.aws." },
      { domain_name = "www.pandurangabp.in", resource_record_name = "_b.www.pandurangabp.in.", resource_record_type = "CNAME", resource_record_value = "_b.acm-validations.aws." },
    ]
  }
}

variables {
  budget_alert_email = "test@example.com"
}

run "cloudfront_mode" {
  command = plan

  assert {
    condition     = length(aws_cloudfront_distribution.site) == 1
    error_message = "CloudFront should be created in cloudfront mode"
  }
  assert {
    condition     = length(aws_route53_record.site_a) == 2 && length(aws_route53_record.pages_apex_a) == 0
    error_message = "Apex and www should alias CloudFront, with no GitHub Pages records"
  }
}

run "github_pages_mode" {
  command = plan

  variables {
    hosting = "github_pages"
  }

  assert {
    condition     = length(aws_cloudfront_distribution.site) == 0 && length(aws_s3_bucket_policy.site) == 0
    error_message = "No CloudFront distribution or bucket policy in github_pages mode"
  }
  assert {
    condition     = length(aws_route53_record.site_a) == 0 && length(aws_route53_record.pages_apex_a) == 1
    error_message = "DNS should point at GitHub Pages"
  }
  assert {
    condition     = one(aws_route53_record.pages_www[*].records) == toset(["pndrng.github.io"])
    error_message = "www should CNAME to the GitHub Pages host"
  }
}

run "rejects_unknown_hosting" {
  command = plan

  variables {
    hosting = "netlify"
  }

  expect_failures = [var.hosting]
}
