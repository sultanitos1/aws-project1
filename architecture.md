# AWS Project 1 — Architecture

## Overview

A cloud-native AWS environment built entirely via Terraform with CI/CD, observability, and a sample application — all within the Free Tier.

## Network Design

```
VPC: 10.0.0.0/16 (us-east-1)
├── Public Subnet: 10.0.1.0/24
│   ├── Internet Gateway
│   ├── Route: 0.0.0.0/0 → IGW
│   ├── EC2 t3.micro (Ubuntu 24.04)
│   │   ├── Elastic IP
│   │   ├── SSH key pair
│   │   └── Cloud-init: Docker, app, CW agent, fail2ban
│   └── Security Group: SSH(22), HTTP(80), App(8080)
│
├── Private Subnet: 10.0.2.0/24 (reserved for future use)
│   └── No internet route
│
├── Route53 Private Zone: company.internal
│   └── ubuntu.company.internal → 10.0.1.10
│
└── S3 Gateway Endpoint (free)
```

## Security

| Layer | Implementation |
|---|---|
| **SSH** | Key-only auth, 0.0.0.0/0, fail2ban |
| **IMDSv2** | Required (prevents SSRF credential theft) |
| **EBS** | Encrypted at rest |
| **IAM** | Least-privilege, no long-lived keys |
| **CI/CD** | OIDC (no secrets in GitHub) |

## Monitoring

- CloudWatch Dashboard: CPU, Memory, Disk, Network
- Alarms: CPU > 80%, Disk > 85%, StatusCheckFailed
- SNS → Email notifications

## Cost

| Resource | Monthly Cost |
|---|---|
| EC2 t3.micro (750 hrs) | $0 |
| EBS 30 GB gp3 | $0 |
| S3 Gateway Endpoint | $0 |
| CloudWatch (8 metrics, 1 dashboard, 3 alarms) | $0 |
| Route53 private zone | $0 |
| EIP (in use) | $0 |
| **Total** | **$0/mo** |
