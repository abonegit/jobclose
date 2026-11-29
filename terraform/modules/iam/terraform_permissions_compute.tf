# Terraform permissions for ECS, CloudWatch and ECR";f143c41a-794e-4487-b42d-2b74c0b4017d]633;C# Terraform permissions for ECS, CloudWatch and ECR

resource "aws_iam_role_policy" "terraform_ecs" {
  name = "${var.project_name}-terraform-ecs"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageECS"
        Effect = "Allow"

        Action = [
          "ecs:DescribeClusters",
          "ecs:DescribeServices",
          "ecs:DescribeTaskDefinition",
          "ecs:ListTaskDefinitions",
          "ecs:CreateCluster",
          "ecs:DeleteCluster",
          "ecs:RegisterTaskDefinition",
          "ecs:DeregisterTaskDefinition",
          "ecs:CreateService",
          "ecs:UpdateService",
          "ecs:DeleteService",
          "ecs:TagResource",
          "ecs:UntagResource",
          "ecs:ListTagsForResource"
        ]

        Resource = "*"
      },
      {
        Sid    = "PassOnlyJobCloseTaskRoles"
        Effect = "Allow"

        Action = [
          "iam:PassRole"
        ]

        Resource = [
          aws_iam_role.execution.arn,
          aws_iam_role.task.arn
        ]

        Condition = {
          StringEquals = {
            "iam:PassedToService" = "ecs-tasks.amazonaws.com"
          }
        }
      }
    ]
  })
}


resource "aws_iam_role_policy" "terraform_cloudwatch" {
  name = "${var.project_name}-terraform-cloudwatch"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeLogGroups"
        Effect = "Allow"

        Action = [
          "logs:DescribeLogGroups"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageJobCloseLogGroup"
        Effect = "Allow"

        Action = [
          "logs:CreateLogGroup",
          "logs:DeleteLogGroup",
          "logs:PutRetentionPolicy",
          "logs:DeleteRetentionPolicy",
          "logs:TagResource",
          "logs:UntagResource",
          "logs:ListTagsForResource"
        ]

        Resource = "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/ecs/${var.project_name}"
      }
    ]
  })
}

# Permissions for Terraform to manage the JobClose ECR repository.


resource "aws_iam_role_policy" "terraform_ecr" {
  name = "${var.project_name}-terraform-ecr"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeAndCreateECRRepository"
        Effect = "Allow"

        Action = [
          "ecr:DescribeRepositories",
          "ecr:CreateRepository"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageJobCloseECRRepository"
        Effect = "Allow"

        Action = [
          "ecr:DeleteRepository",
          "ecr:GetLifecyclePolicy",
          "ecr:PutLifecyclePolicy",
          "ecr:DeleteLifecyclePolicy",
          "ecr:ListTagsForResource",
          "ecr:TagResource",
          "ecr:UntagResource",
          "ecr:GetImageScanningConfiguration",
          "ecr:PutImageScanningConfiguration",
          "ecr:GetImageTagMutability",
          "ecr:PutImageTagMutability"
        ]

        Resource = "arn:aws:ecr:${var.aws_region}:${var.aws_account_id}:repository/${var.project_name}"
      }
    ]
  })
}

# Permissions for Terraform to manage the JobClose RDS database.

