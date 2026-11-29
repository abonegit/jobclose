# Terraform permissions for RDS, Secrets Manager and IAM read-only access";f143c41a-794e-4487-b42d-2b74c0b4017d]633;C# Terraform permissions for RDS, Secrets Manager and IAM read-only access

resource "aws_iam_role_policy" "terraform_rds" {
  name = "${var.project_name}-terraform-rds"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeRDSResources"
        Effect = "Allow"

        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBSubnetGroups",
          "rds:ListTagsForResource"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageJobCloseDatabase"
        Effect = "Allow"

        Action = [
          "rds:CreateDBInstance",
          "rds:ModifyDBInstance",
          "rds:DeleteDBInstance",
          "rds:AddTagsToResource",
          "rds:RemoveTagsFromResource"
        ]

        Resource = [
          "arn:aws:rds:${var.aws_region}:${var.aws_account_id}:db:${var.project_name}-db",
          "arn:aws:rds:${var.aws_region}:${var.aws_account_id}:subgrp:${var.project_name}-db-subnet-group"
        ]
      },
      {
        Sid    = "ManageDBSubnetGroups"
        Effect = "Allow"

        Action = [
          "rds:CreateDBSubnetGroup",
          "rds:ModifyDBSubnetGroup",
          "rds:DeleteDBSubnetGroup"
        ]

        Resource = "arn:aws:rds:${var.aws_region}:${var.aws_account_id}:subgrp:${var.project_name}-db-subnet-group"
      }
    ]
  })
}

# Permissions for Terraform to manage JobClose database secrets.


resource "aws_iam_role_policy" "terraform_secrets" {
  name = "${var.project_name}-terraform-secrets"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageJobCloseDatabaseSecrets"
        Effect = "Allow"

        Action = [
          "secretsmanager:DescribeSecret",
          "secretsmanager:GetSecretValue",
          "secretsmanager:GetResourcePolicy",
          "secretsmanager:CreateSecret",
          "secretsmanager:PutSecretValue",
          "secretsmanager:DeleteSecret",
          "secretsmanager:RestoreSecret",
          "secretsmanager:TagResource",
          "secretsmanager:UntagResource",
          "secretsmanager:ListSecretVersionIds"
        ]

        Resource = [
          "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/database/*"
        ]
      }
    ]
  })
}

# Permissions for Terraform to manage the JobClose load balancer.


resource "aws_iam_role_policy" "terraform_iam_readonly" {
  name = "${var.project_name}-terraform-iam-readonly"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadJobCloseIAMRoles"
        Effect = "Allow"

        Action = [
          "iam:GetRole",
          "iam:GetRolePolicy",
          "iam:ListRolePolicies",
          "iam:ListAttachedRolePolicies",
          "iam:ListRoleTags"
        ]

        Resource = [
          "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-ecs-execution-role",
          "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-ecs-task-role",
          "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-github-actions-role",
          "arn:aws:iam::${var.aws_account_id}:role/${var.project_name}-github-terraform-role"
        ]
      },
      {
        Sid      = "ReadGitHubOIDCProvider"
        Effect   = "Allow"
        Action   = ["iam:GetOpenIDConnectProvider"]
        Resource = aws_iam_openid_connect_provider.github.arn
      },
      {
        Sid      = "ListOIDCProviders"
        Effect   = "Allow"
        Action   = ["iam:ListOpenIDConnectProviders"]
        Resource = "*"
      },
      {
        Sid    = "ReadECSExecutionManagedPolicy"
        Effect = "Allow"

        Action = [
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListPolicyVersions"
        ]

        Resource = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
      }
    ]
  })
}
