# 01 · Portfolio website on AWS with a serverless visitor counter

> My personal portfolio site, [pandurangabp.in](https://pandurangabp.in), served globally over HTTPS from S3 and CloudFront. It has a serverless visitor counter and is built entirely with Terraform and deployed by GitHub Actions.

## Architecture

```mermaid
flowchart LR
  U[Visitor] -->|DNS| R53[Route 53<br/>pandurangabp.in]
  U -->|HTTPS| CF[CloudFront<br/>ACM certificate]
  CF -->|"/* (OAC)"| S3[(S3 bucket<br/>private)]
  CF -->|"/api/*"| APIGW[API Gateway<br/>HTTP API]
  APIGW --> L[Lambda<br/>Python]
  L -->|"ADD visits :1"| DDB[(DynamoDB)]
  GH[GitHub Actions] -->|"OIDC role:<br/>s3 sync + invalidation"| S3
```

| Layer | Service | Why |
|-------|---------|-----|
| DNS | Route 53 (domain registered at Wix, name servers delegated to AWS) | Alias records let the apex domain point at CloudFront, which Wix DNS cannot do |
| TLS | ACM certificate in us-east-1, DNS-validated | Free, auto-renewing; CloudFront requires us-east-1 |
| CDN | CloudFront, PriceClass_200 | Global caching including Indian edge locations; HTTP/2 and HTTP/3; security headers |
| Storage | Private S3 bucket + Origin Access Control | The bucket is never public; only this distribution can read it |
| API | API Gateway HTTP API, served under `/api/*` through CloudFront | Same origin, so no CORS or hard-coded API URL; throttled to cap cost |
| Compute | Lambda (Python 3.13, arm64, 128 MB) | Runs only on request; arm64 is cheaper |
| Data | DynamoDB on-demand, atomic `ADD` update | Concurrent visits never overwrite each other; pay per request |
| CI/CD | GitHub Actions + IAM OIDC role | No long-lived AWS keys in GitHub; the role can only update this bucket and distribution |
| Cost guard | AWS Budgets | Emails at 80% of actual and 100% of forecast monthly spend |

## Security

- The S3 bucket blocks all public access and is encrypted; the bucket policy allows reads only from this CloudFront distribution (`AWS:SourceArn`).
- TLS 1.2+ only; HTTP redirects to HTTPS; the managed security-headers policy adds HSTS, X-Frame-Options and related headers.
- The Lambda role can call `dynamodb:UpdateItem` on one table and write its own logs. Nothing else.
- The GitHub deploy role can be assumed only from `pndrng/aws-cloud-portfolio` on `main`.
- API Gateway throttling (10 req/s, burst 20) limits abuse.

## Cost (estimate)

| Item | Monthly |
|------|---------|
| Route 53 hosted zone | $0.50 |
| S3, CloudFront, Lambda, API Gateway, DynamoDB at portfolio traffic | ~$0 (mostly within free usage) |
| ACM certificate | Free |
| **Total** | **≈ $0.50–1** |

Domain renewal is paid separately to the registrar (Wix), due June 2027.

---

## Deploy it yourself

### Prerequisites

- An AWS account with MFA on root and an admin user or IAM Identity Center login (not root)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), logged in (`aws sts get-caller-identity` works)
- [Terraform ≥ 1.6](https://developer.hashicorp.com/terraform/install)

### Step 1: Configure

```bash
cd 01-portfolio-website/terraform
cp terraform.tfvars.example terraform.tfvars   # then set budget_alert_email
terraform init
```

### Step 2: Create the Route 53 hosted zone first

```bash
terraform apply "-target=aws_route53_zone.main"   # quotes needed in PowerShell
terraform output route53_name_servers
```

### Step 3: Point the domain at Route 53 (in Wix)

In Wix ([official guide](https://support.wix.com/en/article/changing-nameserver-ns-records-for-a-wix-domain)):

1. If the domain is assigned to a Wix site, unassign it first.
2. Go to **Domains → ⋯ (Domain Actions) next to pandurangabp.in → Manage DNS records**.
3. Scroll to **Nameservers → Use custom nameservers**.
4. Wix accepts only **two** name servers. Route 53 gives four; enter two with different endings (e.g. the `.com` and the `.org` one) for redundancy.
5. Click **Continue**, tick the confirmation box, then **Switch nameservers**.

Wait until the change is visible (usually under an hour, sometimes longer):

```bash
nslookup -type=NS pandurangabp.in 8.8.8.8
```

You should see `awsdns` name servers.

### Step 4: Create everything else

```bash
terraform apply
```

This creates the certificate, waits for it to validate, then builds CloudFront (about 5–10 minutes), the API, Lambda, DynamoDB, the GitHub deploy role and the budget. Confirm the AWS Budgets subscription email if one arrives.

### Step 5: Connect GitHub Actions

```bash
terraform output github_variables
```

In GitHub: **Settings → Secrets and variables → Actions → Variables** → add `AWS_REGION`, `AWS_ROLE_ARN`, `SITE_BUCKET` and `CF_DISTRIBUTION_ID` with those values.
Then run **Actions → Deploy portfolio site → Run workflow**. From now on, every push to `01-portfolio-website/site/` on `main` redeploys the site.

Open https://pandurangabp.in 🎉

### Tear down

```bash
aws s3 rm s3://$(terraform output -json github_variables | python3 -c "import json,sys;print(json.load(sys.stdin)['SITE_BUCKET'])") --recursive
terraform destroy
```

Versioned objects may also need deleting from the S3 console (**Empty bucket**) before `destroy` succeeds. Switch the Wix name servers back to Wix's if you stop using AWS DNS.

## Temporary hosting on GitHub Pages

New or unverified AWS accounts can get `AccessDenied: Your account must be verified before you can add new CloudFront resources`. Until AWS Support verifies the account, the site can be served from GitHub Pages with the same domain and DNS:

1. In `terraform.tfvars` add `hosting = "github_pages"`, then run `terraform apply`. This points the domain at GitHub Pages instead of CloudFront.
2. In GitHub, go to **Settings → Pages → Build and deployment → Source** and choose **GitHub Actions**.
3. In GitHub, go to **Settings → Secrets and variables → Actions → Variables** and add `SITE_HOSTING` = `github_pages`.
4. Go to **Actions → Deploy site to GitHub Pages (temporary) → Run workflow**.
5. Go back to **Settings → Pages → Custom domain**, enter `pandurangabp.in` and click **Save**. Once the DNS check passes, tick **Enforce HTTPS**. The certificate can take up to an hour.

The visitor counter stays hidden on GitHub Pages, because its API lives behind CloudFront.

**Switching to CloudFront after verification:**
1. Remove the custom domain under **Settings → Pages** and set **Source** to *None* (or unpublish the site).
2. Set `hosting = "cloudfront"` (or delete the line), then run `terraform apply`.
3. Change `SITE_HOSTING` to `aws`, finish step 5 above (the AWS GitHub variables), then run **Deploy portfolio site**.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `AccessDenied: Your account must be verified before you can add new CloudFront resources` | Open an **Account and billing** support case including the error. Meanwhile use the GitHub Pages fallback above |
| `terraform apply` sits at `aws_acm_certificate_validation` | The Wix name-server change hasn't propagated yet. Wait, or re-run `apply` later (it times out after about 75 minutes) |
| `EntityAlreadyExists` for the OIDC provider | Your account already has one: set `create_github_oidc_provider = false` in `terraform.tfvars` |
| Visitor count shows "–" | Check the Lambda's CloudWatch logs at `/aws/lambda/portfolio-website-counter` |
| Old content after deploy | CloudFront invalidation takes 1–2 minutes |

## What I learned / next improvements

<!-- Fill this in yourself; interviewers read this section. -->
- …
- Next: move Terraform state to S3 with locking; add CloudWatch alarms for Lambda errors; count unique visitors instead of page loads.
