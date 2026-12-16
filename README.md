# AWS Secure Infrastructure Automation

**Terraform | AWS | DevSecOps | Infrastructure as Code | Cloud Security**

[![Terraform Security Pipeline](https://github.com/Emmatos/aws-secure-infrastructure-automation/actions/workflows/terraform-security.yml/badge.svg)](https://github.com/Emmatos/aws-secure-infrastructure-automation/actions/workflows/terraform-security.yml)

## Project Overview

AWS Secure Infrastructure Automation is a security-focused Infrastructure as Code (IaC) project that demonstrates how to design, validate, and security-scan AWS infrastructure configurations using Terraform.

The project applies cloud security principles to infrastructure design and integrates automated security checks into a GitHub Actions CI pipeline.

The objective is to identify infrastructure misconfigurations early, enforce secure configuration practices, and establish a repeatable infrastructure validation process before deployment.

**Project status:** Terraform configuration and CI security validation implemented. AWS deployment has intentionally not been performed.

## Project Objectives

- Design a secure, segmented AWS network architecture.
- Apply least-privilege principles to IAM policies.
- Enable centralized VPC network traffic logging.
- Protect log data using AWS Key Management Service (KMS).
- Define restrictive security group rules.
- Detect infrastructure misconfigurations before deployment.
- Automate Terraform validation and security scanning through GitHub Actions.
- Maintain a zero-cost, local-first development approach.

## Architecture Overview
### Infrastructure Architecture

The following diagram illustrates the Terraform-defined AWS infrastructure, security controls, logging architecture and CI pipeline. Planned application resources are distinguished from implemented configuration.

[View the AWS Infrastructure Architecture Diagram](docs/architecture/aws-secure-infrastructure.md)

The Terraform configuration describes the following infrastructure components:

| Component | Purpose |
|---|---|
| Amazon VPC | Isolated network environment |
| Public subnets | Public network tier |
| Private subnets | Private application and database tiers |
| Internet Gateway | Internet routing for the public tier |
| Route tables | Network traffic segmentation |
| Security Groups | Restrictive network access rules |
| VPC Flow Logs | Network traffic visibility |
| Amazon CloudWatch Logs | Centralized flow log storage |
| AWS KMS | Encryption of flow logs |
| IAM roles and policies | Controlled service and CI permissions |
| GitHub Actions | Automated infrastructure validation |

## Security Controls

### 1. Network Security

- Dedicated VPC with a defined CIDR range.
- Two public and two private subnet configurations across availability zones.
- Separate public and private route tables.
- No automatic public IP assignment to public subnets.
- No NAT Gateway, avoiding unnecessary infrastructure costs.

### 2. Security Group Controls

The configuration defines separate security groups for:

- Application Load Balancer
- Application tier
- Database tier

Traffic rules are explicitly scoped:

- HTTPS traffic on TCP 443 to the load balancer.
- Application traffic on TCP 8080 from the load balancer.
- Database traffic on TCP 5432 from the application tier.

The default VPC security group is configured with restricted ingress and egress.

### 3. Logging and Encryption

- VPC Flow Logs configured to capture all traffic.
- CloudWatch Logs as the centralized destination.
- Log retention configured for 365 days.
- AWS KMS encryption with automatic key rotation enabled.
- Dedicated IAM role for VPC Flow Logs delivery.

### 4. Identity and Access Management

The configuration includes:

- GitHub Actions OIDC trust policy.
- Repository and branch restrictions.
- A dedicated GitHub Actions IAM role.
- A preliminary read-only infrastructure planning policy.

The OIDC provider and IAM resources are configuration definitions only; they have not been provisioned in AWS.

## DevSecOps and CI Pipeline

GitHub Actions automates the following checks whenever changes are pushed to the main branch or submitted through a pull request.

| Tool | Purpose |
|---|---|
| Terraform | Infrastructure provisioning language and validation |
| TFLint | Terraform static analysis |
| Checkov | Infrastructure security and compliance scanning |
| GitHub Actions | Continuous integration automation |

### CI Pipeline Stages

1. Repository checkout.
2. Terraform installation.
3. Terraform formatting check.
4. Terraform initialization.
5. Terraform validation.
6. TFLint initialization and analysis.
7. Checkov security scanning.

**Latest recorded result:** GitHub Actions Terraform Security Pipeline completed successfully.

Checkov uses a temporary soft-fail for `CKV2_AWS_5`, covering three security groups that are not yet attached to deployed resources. These findings remain visible and are not represented as resolved.

## Technology Stack

- Terraform 1.16.5
- AWS Terraform Provider 6.74.0
- TFLint 0.66.0
- Checkov 3.4.11
- GitHub Actions
- AWS VPC
- AWS IAM
- AWS KMS
- Amazon CloudWatch Logs
- Git and GitHub

## Repository Structure

```text
├── terraform/
│   ├── modules/
│   └── environments/
│       └── dev/
│           ├── versions.tf
│           ├── providers.tf
│           ├── variables.tf
│           ├── main.tf
│           ├── outputs.tf
│           ├── security.tf
│           ├── logging.tf
│           ├── network.tf
│           ├── routing.tf
│           ├── security-groups.tf
│           ├── iam.tf
│           └── .terraform.lock.hcl
│
├── tests/
├── .gitignore
├── .tflint.hcl
└── README.md
```

## Local Validation

Clone the repository:

```powershell
git clone https://github.com/Emmatos/aws-secure-infrastructure-automation.git

cd aws-secure-infrastructure-automation
```

Initialize Terraform without configuring a remote backend:

```powershell
terraform -chdir=terraform/environments/dev init -backend=false -lockfile=readonly
```

Validate the configuration:

```powershell
terraform -chdir=terraform/environments/dev validate
```

Check Terraform formatting:

```powershell
terraform -chdir=terraform/environments/dev fmt -check -recursive
```

Run TFLint:

```powershell
tflint --init --chdir=terraform/environments/dev

tflint --chdir=terraform/environments/dev
```

Run Checkov (after activating the project's Python virtual environment and installing Checkov):

```powershell
checkov -d terraform/environments/dev --framework terraform --soft-fail-on CKV2_AWS_5
```

## Cost and Deployment Strategy

This project is maintained as a local-first cloud security portfolio project.

- Terraform configuration is developed and validated locally.
- GitHub Actions performs automated checks using hosted CI runners.
- No AWS infrastructure has been deployed.
- No NAT Gateway, EC2 instances, RDS databases, or other billable AWS resources have been created for this project.

The architecture is designed to demonstrate secure infrastructure practices without requiring an active AWS deployment.

## Future Improvements

- Attach security groups to their intended application resources.
- Complete application load balancer and compute tier definitions.
- Add database infrastructure with encryption and private connectivity.
- Expand automated policy testing.
- Improve Terraform module reusability.
- Introduce deployment approval gates before any future AWS deployment.

## Professional Skills Demonstrated

- Cloud Security Engineering
- Infrastructure as Code (Terraform)
- AWS Network Security
- IAM and Least-Privilege Access
- Encryption and Key Management
- Security Monitoring and Logging
- DevSecOps
- CI/CD Pipeline Automation
- Infrastructure Misconfiguration Detection

## Author

**Emmanuel T. Obidike**

Pharmacist | Cloud Security Engineer | DevOps Engineer

GitHub: https://github.com/Emmatos

LinkedIn: https://www.linkedin.com/in/pharm-emma-obidike/

---

*This project is an educational and professional portfolio demonstration of secure AWS infrastructure design and automated security validation. It is not a production deployment.*