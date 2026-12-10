# CL-V6: identities without keys.
#  1. The pipeline: GitHub Actions presents a signed token for one repository and branch,
#     and swaps it for credentials, valid under an hour, for a role that can push to one registry.
#  2. The uploads pod: its service account is mapped to a role that can read one bucket.
# Uses the provider, variables and cluster from cluster.tf in this folder.

variable "github_repo" {
  description = "The repository allowed to push images, as owner/name"
  type        = string
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "uploads_bucket" {
  description = "The bucket the uploads pod may read (CL-V7 creates one)"
  type        = string
}

# ---- 1. The pipeline ----

resource "aws_ecr_repository" "shop" {
  name                 = "shop"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true # practice cleanup; production keeps images

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Trust tokens signed by GitHub Actions.
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

# The trust policy: only this repository, only this branch.
data "aws_iam_policy_document" "ci_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:ref:refs/heads/${var.github_branch}"]
    }
  }
}

resource "aws_iam_role" "ci_push" {
  name                 = "${var.cluster_name}-ci-push-images"
  assume_role_policy   = data.aws_iam_policy_document.ci_trust.json
  max_session_duration = 3600
}

data "aws_iam_policy_document" "ci_push" {
  statement {
    sid       = "LogIn"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }
  statement {
    sid = "PushToShopOnly"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
    ]
    resources = [aws_ecr_repository.shop.arn]
  }
}

resource "aws_iam_role_policy" "ci_push" {
  name   = "push-shop-images"
  role   = aws_iam_role.ci_push.id
  policy = data.aws_iam_policy_document.ci_push.json
}

# ---- 2. The uploads pod ----

data "aws_iam_policy_document" "pod_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "uploads_reader" {
  name               = "${var.cluster_name}-uploads-reader"
  assume_role_policy = data.aws_iam_policy_document.pod_trust.json
}

data "aws_iam_policy_document" "uploads_read" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${var.uploads_bucket}"]
  }
  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::${var.uploads_bucket}/*"]
  }
}

resource "aws_iam_role_policy" "uploads_read" {
  name   = "read-uploads"
  role   = aws_iam_role.uploads_reader.id
  policy = data.aws_iam_policy_document.uploads_read.json
}

# Only the service account "uploads" in namespace "shop" gets this role. Any other pod is refused.
resource "aws_eks_pod_identity_association" "uploads" {
  cluster_name    = aws_eks_cluster.shop.name
  namespace       = "shop"
  service_account = "uploads"
  role_arn        = aws_iam_role.uploads_reader.arn
}

output "ci_role_arn" {
  description = "Put this in the workflow's role-to-assume"
  value       = aws_iam_role.ci_push.arn
}

output "registry" {
  value = aws_ecr_repository.shop.repository_url
}
