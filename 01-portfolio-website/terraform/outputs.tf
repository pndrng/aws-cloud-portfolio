output "route53_name_servers" {
  description = "Paste these four into Wix: Domains > pandurangabp.in > Advanced > Change name servers."
  value       = aws_route53_zone.main.name_servers
}

output "site_url" {
  value = "https://${var.domain_name}"
}

output "cloudfront_domain" {
  value = aws_cloudfront_distribution.site.domain_name
}

# Values for the GitHub repository variables used by the deploy workflow.
output "github_variables" {
  value = {
    AWS_REGION         = var.region
    AWS_ROLE_ARN       = aws_iam_role.github_deploy.arn
    SITE_BUCKET        = aws_s3_bucket.site.bucket
    CF_DISTRIBUTION_ID = aws_cloudfront_distribution.site.id
  }
}
