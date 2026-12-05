# AWS Cloud Portfolio

Hands-on AWS projects built while preparing for the **AWS Certified Solutions Architect – Associate (SAA-C03)** and **AWS Certified Data Engineer – Associate (DEA-C01)** exams.
Every project is defined with **Terraform**, deployed through **GitHub Actions**, and documented with its architecture, design decisions, security and cost.

🌐 **Live site:** [pandurangabp.in](https://pandurangabp.in) (hosted on AWS by project 01)

## Projects

| # | Project | Key AWS services | Status |
|---|---------|------------------|--------|
| 01 | [Portfolio website + serverless visitor counter](01-portfolio-website/) | S3, CloudFront, Route 53, ACM, API Gateway, Lambda, DynamoDB, IAM (OIDC), Budgets | 🚧 Building |
| 02 | Highly available 3-tier web app | VPC, ALB, Auto Scaling, EC2, RDS Multi-AZ, ElastiCache, CloudWatch | Planned |
| 03 | Serverless event-driven app | S3 events, Lambda, SQS, SNS, DynamoDB, Cognito | Planned |
| 04 | Data lake pipeline | S3, Glue (crawler + PySpark), Athena, Step Functions, EventBridge, QuickSight | Planned |
| 05 | Real-time streaming pipeline | Kinesis Data Streams, Firehose, Lambda, S3, Athena | Planned |

## Principles used in every project

- **Infrastructure as code:** everything can be rebuilt with `terraform apply` and removed with `terraform destroy`.
- **Least privilege:** each component gets only the IAM permissions it needs; CI/CD uses OIDC, so there are no stored AWS keys.
- **Cost control:** AWS Budgets alerts, pay-per-request services, and resources torn down after demos.
- **Documented trade-offs:** each README explains *why* each service was chosen, not just *what* was built.

## Repository layout

```
.
├── 01-portfolio-website/   # one folder per project: terraform/, src/, site/ or app/, README.md
├── docs/
│   └── PROJECT_README_TEMPLATE.md
└── .github/workflows/      # deploys and checks (terraform fmt/validate, unit tests)
```

## Certifications

- AWS Certified Solutions Architect – Associate (SAA-C03): in progress
- AWS Certified Data Engineer – Associate (DEA-C01): planned
