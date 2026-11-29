# Terraform permissions for networking, ALB, ACM and Route 53";f143c41a-794e-4487-b42d-2b74c0b4017d]633;C# Terraform permissions for networking, ALB, ACM and Route 53

resource "aws_iam_role_policy" "terraform_networking" {
  name = "${var.project_name}-terraform-networking"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeNetworkingResources"
        Effect = "Allow"

        Action = [
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeVpcs",
          "ec2:DescribeVpcAttribute",
          "ec2:DescribeInternetGateways",
          "ec2:DescribeSubnets",
          "ec2:DescribeRouteTables",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSecurityGroupRules",
          "ec2:DescribeTags"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageVpcAndSubnets"
        Effect = "Allow"

        Action = [
          "ec2:CreateVpc",
          "ec2:DeleteVpc",
          "ec2:ModifyVpcAttribute",
          "ec2:CreateInternetGateway",
          "ec2:AttachInternetGateway",
          "ec2:DetachInternetGateway",
          "ec2:DeleteInternetGateway",
          "ec2:CreateSubnet",
          "ec2:DeleteSubnet",
          "ec2:ModifySubnetAttribute"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageRoutes"
        Effect = "Allow"

        Action = [
          "ec2:CreateRouteTable",
          "ec2:DeleteRouteTable",
          "ec2:AssociateRouteTable",
          "ec2:DisassociateRouteTable",
          "ec2:CreateRoute",
          "ec2:DeleteRoute"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageSecurityGroups"
        Effect = "Allow"

        Action = [
          "ec2:CreateSecurityGroup",
          "ec2:DeleteSecurityGroup",
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:RevokeSecurityGroupIngress",
          "ec2:AuthorizeSecurityGroupEgress",
          "ec2:RevokeSecurityGroupEgress"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageNetworkingTags"
        Effect = "Allow"

        Action = [
          "ec2:CreateTags",
          "ec2:DeleteTags"
        ]

        Resource = "*"
      }
    ]
  })
}

# Permissions for Terraform to manage JobClose ECS and CloudWatch Logs.


resource "aws_iam_role_policy" "terraform_alb" {
  name = "${var.project_name}-terraform-alb"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "DescribeLoadBalancingResources"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:DescribeLoadBalancers",
          "elasticloadbalancing:DescribeLoadBalancerAttributes",
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTargetGroupAttributes",
          "elasticloadbalancing:DescribeListeners",
          "elasticloadbalancing:DescribeListenerAttributes",
          "elasticloadbalancing:DescribeRules",
          "elasticloadbalancing:DescribeTags"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageJobCloseLoadBalancer"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:CreateLoadBalancer",
          "elasticloadbalancing:DeleteLoadBalancer",
          "elasticloadbalancing:ModifyLoadBalancerAttributes",
          "elasticloadbalancing:CreateTargetGroup",
          "elasticloadbalancing:DeleteTargetGroup",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:CreateListener",
          "elasticloadbalancing:DeleteListener",
          "elasticloadbalancing:ModifyListener",
          "elasticloadbalancing:AddTags",
          "elasticloadbalancing:RemoveTags"
        ]

        Resource = "*"
      }
    ]
  })
}

# Permissions for Terraform to manage SSL certificates.


resource "aws_iam_role_policy" "terraform_acm" {
  name = "${var.project_name}-terraform-acm"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ManageCertificates"
        Effect = "Allow"

        Action = [
          "acm:DescribeCertificate",
          "acm:ListCertificates",
          "acm:RequestCertificate",
          "acm:DeleteCertificate",
          "acm:AddTagsToCertificate",
          "acm:RemoveTagsFromCertificate",
          "acm:ListTagsForCertificate"
        ]

        Resource = "*"
      }
    ]
  })
}

# Permissions for Terraform to manage JobClose DNS records.

resource "aws_iam_role_policy" "terraform_route53" {
  name = "${var.project_name}-terraform-route53"
  role = aws_iam_role.github_actions_terraform.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadHostedZoneAndRecords"
        Effect = "Allow"

        Action = [
          "route53:ListHostedZonesByName",
          "route53:GetHostedZone",
          "route53:ListResourceRecordSets",
          "route53:ListTagsForResource",
          "route53:ListHostedZones",
          "route53:GetChange"
        ]

        Resource = "*"
      },
      {
        Sid    = "ManageDNSRecords"
        Effect = "Allow"

        Action = [
          "route53:ChangeResourceRecordSets"
        ]

        Resource = "arn:aws:route53:::hostedzone/*"
      }
    ]
  })
}

# Allow Terraform GitHub Actions to inspect IAM resources.
# No IAM creation, modification or deletion permissions are granted.

