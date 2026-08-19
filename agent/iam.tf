# Pod Identity trust: principal is pods.eks.amazonaws.com and MUST allow sts:TagSession too (Pod
# Identity attaches session tags; omitting it silently breaks every AssumeRole).
data "aws_iam_policy_document" "env0_agent_trust" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
    ]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "env0_agent" {
  name               = "env0-agent-deploy-role"
  assume_role_policy = data.aws_iam_policy_document.env0_agent_trust.json
}

data "aws_iam_policy_document" "env0_agent" {
  statement {
    sid       = "StateBucketList"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.state_bucket}"]
  }
  statement {
    sid    = "StateObjectsReadWrite"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = ["arn:aws:s3:::${var.state_bucket}/*"]
  }

  statement {
    sid    = "StateLockTable"
    effect = "Allow"
    actions = [
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
    ]
    resources = ["arn:aws:dynamodb:${var.region}:${var.account_id}:table/${var.lock_table}"]
  }

  # eks:DescribeCluster has no resource scope; must be "*".
  statement {
    sid       = "EksDescribe"
    effect    = "Allow"
    actions   = ["eks:DescribeCluster"]
    resources = ["*"]
  }

  # ACM actions take no useful resource ARN here; "*". Tighten before prod.
  statement {
    sid    = "AcmWildcardCertLifecycle"
    effect = "Allow"
    actions = [
      "acm:RequestCertificate",
      "acm:DescribeCertificate",
      "acm:DeleteCertificate",
      "acm:ListCertificates",
      "acm:AddTagsToCertificate",
      "acm:ListTagsForCertificate",
      "acm:RemoveTagsFromCertificate",
    ]
    resources = ["*"]
  }

  # Route53: several of these actions take no resource scope; "*" for the PoC. Tighten to the zone ARN before prod.
  statement {
    sid    = "Route53CertValidation"
    effect = "Allow"
    actions = [
      "route53:ChangeResourceRecordSets",
      "route53:ListResourceRecordSets",
      "route53:GetChange",
      "route53:ListHostedZones",
      "route53:ListHostedZonesByName",
      "route53:GetHostedZone",
      "route53:ListTagsForResource",
    ]
    resources = ["*"]
  }

  # Read-only ELBv2 describes for a post-apply ALB health check; Describe* takes no resource scope.
  statement {
    sid    = "AlbHealthCheckReadOnly"
    effect = "Allow"
    actions = [
      "elasticloadbalancing:DescribeLoadBalancers",
      "elasticloadbalancing:DescribeTargetGroups",
      "elasticloadbalancing:DescribeTargetHealth",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "env0_agent" {
  name   = "env0-agent-deploy-policy"
  role   = aws_iam_role.env0_agent.id
  policy = data.aws_iam_policy_document.env0_agent.json
}
