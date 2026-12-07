output "route53_name_servers" {
  description = "Wix accepts two: Domains > Domain Actions > Manage DNS records > Nameservers > Use custom nameservers. Pick two with different endings (.com, .net, .org, .co.uk)."
  value       = aws_route53_zone.main.name_servers
}

output "site_url" {
  value = "https://${var.domain_name}"
}

output "hosting" {
  value = var.hosting
}

output "cloudfront_domain" {
  value = try(aws_cloudfront_distribution.site[0].domain_name, null)
}

# Values for the GitHub repository variables used by the deploy workflow.
output "github_variables" {
  value = {
    AWS_REGION         = var.region
    AWS_ROLE_ARN       = aws_iam_role.github_deploy.arn
    SITE_BUCKET        = aws_s3_bucket.site.bucket
    CF_DISTRIBUTION_ID = try(aws_cloudfront_distribution.site[0].id, "not created (hosting = github_pages)")
  }
}
