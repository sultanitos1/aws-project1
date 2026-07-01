# AWS Project 1

A cloud-native AWS environment built entirely via Terraform with CI/CD, observability, and a sample application — all within the Free Tier ($0/mo).

## Quick Start

### 1. Bootstrap remote state (one-time)

```bash
bash scripts/bootstrap-state.sh
```

### 2. Configure variables

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Deploy

```bash
cd terraform
terraform init
terraform apply
```

### 4. Verify

```bash
# SSH into the instance
ssh -i <your-key>.pem ubuntu@$(terraform output -raw instance_public_ip)

# Check cloud-init status
cloud-init status --wait

# Test the app
curl http://$(terraform output -raw instance_public_ip)
```

### 5. Confirm SNS subscription

Check your email and click the confirmation link from AWS Notifications.

### 6. Set up CI/CD

1. Note the `github_actions_role_arn` output from `terraform apply`
2. Add it as a GitHub Secret: `AWS_ROLE_ARN`
3. Push to GitHub — CI runs `terraform plan` on PRs, `terraform apply` on main

## Project Structure

```
├── terraform/          # Infrastructure as Code
├── cloud-init/         # EC2 bootstrap configuration
├── scripts/            # Helper scripts
└── .github/workflows/  # CI/CD pipeline
```

## What Gets Built

- VPC with public + private subnets
- EC2 t3.micro (Ubuntu 24.04) with Elastic IP
- SSH access (key-only auth)
- CloudWatch dashboard + alarms
- Route53 private DNS (company.internal)
- GitHub Actions CI with OIDC
- Sample nginx app on port 80

## Cost

$0/month — everything within AWS Free Tier for 12 months.
