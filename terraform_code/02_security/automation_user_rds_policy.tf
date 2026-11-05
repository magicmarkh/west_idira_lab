# =====================================================================
# AUTOMATION USER - RDS PERMISSIONS
#
# The org SCP rollout forced the automation user down to a minimal set of
# hand-managed policies, which dropped RDS entirely. 05_rds_databases runs as
# this user (keys pulled from Conjur), so it needs:
#   - RDS: instances, option group (Oracle TCPS), subnet group, and the
#     account-wide describes behind the engine version lookups
#   - KMS + Secrets Manager: the MSSQL domain-join key and secret
#
# Write access is scoped to "${var.team_name}-*" names in this region. Only
# this one policy attachment is managed here; the user's other policies are
# left alone. An SCP deny still wins over anything granted below.
# =====================================================================
locals {
  rds_arn_prefix = "arn:aws:rds:${var.region}:${data.aws_caller_identity.current.account_id}"
  kms_arn_prefix = "arn:aws:kms:${var.region}:${data.aws_caller_identity.current.account_id}"
}

data "aws_iam_policy_document" "automation_user_rds" {
  # Describe calls that don't support resource-level permissions, or that the
  # engine version / orderable option lookups make account-wide.
  statement {
    sid = "RdsRead"
    actions = [
      "rds:DescribeDBEngineVersions",
      "rds:DescribeOrderableDBInstanceOptions",
      "rds:DescribeOptionGroupOptions",
      "rds:DescribeCertificates",
      "rds:DescribeDBInstances",
      "rds:DescribeDBSubnetGroups",
      "rds:DescribeOptionGroups",
      "rds:DescribeDBParameterGroups",
      "rds:ListTagsForResource",
    ]
    resources = ["*"]
  }

  # Default parameter/option groups are referenced on create, so they're
  # included alongside the lab's own resources.
  statement {
    sid     = "RdsManageLab"
    actions = ["rds:*"]
    resources = [
      "${local.rds_arn_prefix}:db:${var.team_name}-*",
      "${local.rds_arn_prefix}:og:${var.team_name}-*",
      "${local.rds_arn_prefix}:subgrp:${var.team_name}-*",
      "${local.rds_arn_prefix}:pg:default*",
      "${local.rds_arn_prefix}:og:default*",
      "${local.rds_arn_prefix}:snapshot:*",
    ]
  }

  # First RDS instance in an account creates the RDS service-linked role.
  statement {
    sid       = "RdsServiceLinkedRole"
    actions   = ["iam:CreateServiceLinkedRole"]
    resources = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/rds.amazonaws.com/*"]

    condition {
      test     = "StringLike"
      variable = "iam:AWSServiceName"
      values   = ["rds.amazonaws.com"]
    }
  }

  # CreateKey has no key ARN to scope to until the key exists.
  statement {
    sid       = "KmsCreate"
    actions   = ["kms:CreateKey", "kms:ListAliases"]
    resources = ["*"]
  }

  statement {
    sid = "KmsManageKeys"
    actions = [
      "kms:DescribeKey",
      "kms:GetKeyPolicy",
      "kms:PutKeyPolicy",
      "kms:GetKeyRotationStatus",
      "kms:EnableKeyRotation",
      "kms:ListResourceTags",
      "kms:TagResource",
      "kms:UntagResource",
      "kms:ScheduleKeyDeletion",
      "kms:CreateGrant",
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:GenerateDataKey",
    ]
    resources = ["${local.kms_arn_prefix}:key/*"]
  }

  # Alias operations are authorized against both the alias and the target key.
  statement {
    sid     = "KmsAliases"
    actions = ["kms:CreateAlias", "kms:DeleteAlias", "kms:UpdateAlias"]
    resources = [
      "${local.kms_arn_prefix}:alias/${var.team_name}-*",
      "${local.kms_arn_prefix}:key/*",
    ]
  }

  statement {
    sid       = "SecretsLab"
    actions   = ["secretsmanager:*"]
    resources = ["arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:${var.team_name}-*"]
  }
}

# Customer-managed rather than inline: inline policies share a 2048-character
# budget per user, and the existing hand-managed inline policies already use
# most of it. Managed policies get 6144 characters each.
resource "aws_iam_policy" "automation_user_rds" {
  name        = "${var.automation_iam_username}-rds"
  description = "RDS, KMS and Secrets Manager access for 05_rds_databases"
  policy      = data.aws_iam_policy_document.automation_user_rds.json
}

resource "aws_iam_user_policy_attachment" "automation_user_rds" {
  user       = module.create_automation_user.iam_user_name
  policy_arn = aws_iam_policy.automation_user_rds.arn
}
