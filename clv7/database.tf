# CL-V7: a managed PostgreSQL in the private subnets, reachable only from the app servers' group.
# Apply clv2 (network) and clv3/access (groups) first. storage.tf, in this folder, adds the bucket.
# Practice settings are marked; comments say what production uses instead.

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

variable "instance_class" {
  description = "Check which size your free offer covers"
  type        = string
  default     = "db.t4g.micro"
}

variable "standby" {
  description = "A standby in a second zone (Multi-AZ). Roughly doubles the cost: off for practice, on for production."
  type        = bool
  default     = false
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

# From CL-V3: accepts 5432 from the app servers' group only.
data "aws_security_group" "db" {
  vpc_id = data.aws_vpc.lab.id
  name   = "lab-db"
}

resource "aws_db_subnet_group" "lab" {
  name       = "lab-db"
  subnet_ids = data.aws_subnets.private.ids
}

resource "aws_db_instance" "shop" {
  identifier     = "lab-shop"
  engine         = "postgres"
  engine_version = "16"
  instance_class = var.instance_class

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "shop"
  username = "shopadmin"
  # Nobody chooses the password: the service generates it, keeps it in Secrets Manager, and can rotate it.
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.lab.name
  vpc_security_group_ids = [data.aws_security_group.db.id]
  publicly_accessible    = false
  multi_az               = var.standby

  # Daily snapshots plus the change log: restore to any second in the last 7 days.
  backup_retention_period = 7
  backup_window           = "02:00-03:00"
  copy_tags_to_snapshot   = true

  auto_minor_version_upgrade = true

  # Practice cleanup. Production: deletion_protection = true, skip_final_snapshot = false,
  # and a final_snapshot_identifier, so a destroy can't lose the data.
  deletion_protection = false
  skip_final_snapshot = true
}

output "endpoint" {
  value = aws_db_instance.shop.address
}

output "password_secret_arn" {
  description = "Where the generated admin password lives"
  value       = aws_db_instance.shop.master_user_secret[0].secret_arn
}
