# CL-V6: a managed Kubernetes cluster (EKS) in the CL-V2 network, with access through who you already are.
# The control plane charges by the hour from the moment it exists, whether or not anything runs on it.
# Private nodes need a way out to pull images: apply clv2 with create_nat_gateway = true first.
# identity.tf, in this folder, adds the pipeline and pod identities.

terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}

variable "region" {
  type    = string
  default = "eu-west-1"
}

variable "owner" {
  type = string
}

variable "delete_by" {
  type = string
}

variable "cluster_name" {
  type    = string
  default = "shop"
}

variable "kubernetes_version" {
  description = "A version the provider currently supports in standard (not extended) support"
  type        = string
  default     = "1.33"
}

variable "admin_principal_arn" {
  description = "The IAM role you sign in with every day (your Identity Center admin role's ARN), mapped to cluster admin"
  type        = string
}

variable "api_allowed_cidrs" {
  description = "Addresses allowed to reach the cluster's API from the internet: your own, as a /32"
  type        = list(string)
}

variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project  = "cloud-lab"
      Owner    = var.owner
      DeleteBy = var.delete_by
    }
  }
}

data "aws_vpc" "lab" {
  tags = { Name = "lab-network" }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.lab.id]
  }
  tags = { Tier = "private" }
}

# ---- The control plane: run by the provider ----

data "aws_iam_policy_document" "eks_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  name               = "${var.cluster_name}-eks-cluster"
  assume_role_policy = data.aws_iam_policy_document.eks_assume.json
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_eks_cluster" "shop" {
  name     = var.cluster_name
  version  = var.kubernetes_version
  role_arn = aws_iam_role.cluster.arn

  vpc_config {
    subnet_ids              = data.aws_subnets.private.ids
    endpoint_private_access = true
    endpoint_public_access  = true
    public_access_cidrs     = var.api_allowed_cidrs
  }

  # Access entries: people get in through their IAM identity, not a shared admin file.
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = false
  }

  depends_on = [aws_iam_role_policy_attachment.cluster]
}

# Your daily role is cluster admin. Teammates get their own entries, with less access
# (for example AmazonEKSViewPolicy, scoped to their namespaces).
resource "aws_eks_access_entry" "admin" {
  cluster_name  = aws_eks_cluster.shop.name
  principal_arn = var.admin_principal_arn
}

resource "aws_eks_access_policy_association" "admin" {
  cluster_name  = aws_eks_cluster.shop.name
  principal_arn = aws_eks_access_entry.admin.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# ---- The nodes: yours to size and upgrade ----

data "aws_iam_policy_document" "node_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "node" {
  name               = "${var.cluster_name}-eks-node"
  assume_role_policy = data.aws_iam_policy_document.node_assume.json
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
  ])
  role       = aws_iam_role.node.name
  policy_arn = each.value
}

# Two nodes, one per zone, in the private subnets; at least two, at most three; replaced one at a time.
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.shop.name
  node_group_name = "main"
  node_role_arn   = aws_iam_role.node.arn
  subnet_ids      = data.aws_subnets.private.ids
  instance_types  = [var.node_instance_type]

  scaling_config {
    desired_size = 2
    min_size     = 2
    max_size     = 3
  }

  update_config {
    max_unavailable = 1
  }

  depends_on = [aws_iam_role_policy_attachment.node]
}

# Lets pods get their own short-lived credentials (identity.tf maps the uploads pod).
resource "aws_eks_addon" "pod_identity" {
  cluster_name = aws_eks_cluster.shop.name
  addon_name   = "eks-pod-identity-agent"
  depends_on   = [aws_eks_node_group.main]
}

output "cluster_name" {
  value = aws_eks_cluster.shop.name
}

output "kubeconfig_command" {
  description = "Writes a kubeconfig that asks for a short-lived token every time"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${aws_eks_cluster.shop.name}"
}
