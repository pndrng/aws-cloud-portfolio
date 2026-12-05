# NN · Project name

> One sentence: what this does and who it is for.

**Live demo / video:** <link to the site, or a 2–3 minute Loom/YouTube recording if the stack is torn down>

## Problem

What problem does this solve? Describe a realistic scenario (e.g., "a retailer needs nightly sales reports from raw CSV exports").

## Architecture

```mermaid
flowchart LR
  A[Source] --> B[Service] --> C[Destination]
```

<!-- Or export a draw.io diagram to docs/architecture.png and embed it. -->

## Design decisions

| Decision | Chosen | Alternatives considered | Why |
|----------|--------|-------------------------|-----|
| Compute | e.g. Lambda | EC2, ECS Fargate | Spiky traffic, no servers to manage, near-zero idle cost |

## Security

- IAM: least-privilege roles (list them)
- Encryption at rest / in transit
- Network: public vs. private subnets, security groups
- Secrets: where they live (SSM Parameter Store / Secrets Manager), never in Git

## Reliability & performance

Multi-AZ, retries, dead-letter queues, caching, scaling limits, and what happens when a component fails.

## Cost

| Resource | Estimated monthly cost | Notes |
|----------|------------------------|-------|
| | | |

## Deploy

```bash
cd terraform
terraform init
terraform apply
```

## Tear down

```bash
terraform destroy
```

## What I learned / what I'd improve next

- …

## Screenshots

`docs/screenshots/`
