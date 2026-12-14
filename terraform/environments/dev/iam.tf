
# GitHub Actions OIDC trust policy
data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    sid     = "AllowGitHubActionsOIDC"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:${var.github_repository}:ref:refs/heads/${var.github_branch}"
      ]
    }
  }
}

# IAM role for GitHub Actions
resource "aws_iam_role" "github_actions" {
  name                 = "telco-github-actions-deployment-role"
  description          = "IAM role for secure GitHub Actions OIDC authentication"
  assume_role_policy   = data.aws_iam_policy_document.github_actions_assume_role.json
  max_session_duration = 3600

  tags = {
    Name        = "telco-github-actions-role"
    Environment = "dev"
    ManagedBy   = "Terraform"
    Purpose     = "GitHub-Actions-OIDC"
  }
}

# Read-only permissions for Terraform planning
data "aws_iam_policy_document" "github_actions_plan" {
  statement {
    sid    = "ReadNetworkInfrastructure"
    effect = "Allow"

    actions = [
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeRouteTables",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSecurityGroupRules",
      "ec2:DescribeFlowLogs"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ReadCloudWatchLogGroups"
    effect = "Allow"

    actions = [
      "logs:DescribeLogGroups"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ReadCloudWatchLogGroupTags"
    effect = "Allow"

    actions = [
      "logs:ListTagsForResource"
    ]

    resources = [
      aws_cloudwatch_log_group.vpc_flow_logs.arn
    ]
  }

  statement {
    sid    = "ReadKmsConfiguration"
    effect = "Allow"

    actions = [
      "kms:DescribeKey",
      "kms:GetKeyPolicy",
      "kms:GetKeyRotationStatus",
      "kms:ListResourceTags"
    ]

    resources = [
      aws_kms_key.vpc_flow_logs.arn
    ]
  }

  statement {
    sid    = "ReadIamRolesAndPolicies"
    effect = "Allow"

    actions = [
      "iam:GetRole",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListRoleTags"
    ]

    resources = [
      aws_iam_role.github_actions.arn,
      aws_iam_role.vpc_flow_logs.arn
    ]
  }
}

# Attach read-only planning permissions
resource "aws_iam_role_policy" "github_actions_plan" {
  name   = "telco-github-actions-terraform-plan"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_plan.json
}
