# CL-V3: the three-group chain and a network ACL, on top of the CL-V2 network.
# It finds the network by its tags (Name = lab-network, Tier = public/private), so apply clv2 first.
#   load balancer  <- HTTPS (and HTTP, for practice) from anyone
#   app servers    <- 8080 only from the load balancer's group
#   database       <- 5432 only from the app servers' group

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

variable "blocked_cidr" {
  description = "A range to deny at the public subnets' door. The default is a documentation range, never a real one."
  type        = string
  default     = "198.51.100.0/24"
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

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.lab.id]
  }
  tags = { Tier = "public" }
}

# ---- Security groups: stateful, allow-only, one per tier ----

resource "aws_security_group" "lb" {
  name        = "lab-lb"
  description = "Load balancer: HTTPS from anyone"
  vpc_id      = data.aws_vpc.lab.id
  tags        = { Name = "lab-lb" }
}

resource "aws_security_group" "app" {
  name        = "lab-app"
  description = "App servers: 8080 from the load balancer only"
  vpc_id      = data.aws_vpc.lab.id
  tags        = { Name = "lab-app" }
}

resource "aws_security_group" "db" {
  name        = "lab-db"
  description = "Database: 5432 from the app servers only"
  vpc_id      = data.aws_vpc.lab.id
  tags        = { Name = "lab-db" }
}

resource "aws_vpc_security_group_ingress_rule" "lb_https" {
  security_group_id = aws_security_group.lb.id
  description       = "HTTPS from the internet: this is the front door"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "lb_http" {
  security_group_id = aws_security_group.lb.id
  description       = "HTTP from the internet: practice without a certificate (CL-V4), or the redirect to HTTPS"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "lb_to_app" {
  security_group_id            = aws_security_group.lb.id
  description                  = "Forward requests and health checks to the app servers"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}

resource "aws_vpc_security_group_ingress_rule" "app_from_lb" {
  security_group_id            = aws_security_group.app.id
  description                  = "Requests and health checks from the load balancer, nothing else"
  referenced_security_group_id = aws_security_group.lb.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  description                  = "Queries to the database"
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}

resource "aws_vpc_security_group_egress_rule" "app_https_out" {
  security_group_id = aws_security_group.app.id
  description       = "HTTPS out, for updates and cloud APIs (needs the NAT gateway or VPC endpoints)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  description                  = "PostgreSQL from the app servers, nothing else"
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 5432
  to_port                      = 5432
}
# The database group has no egress rule: it only answers, and replies are allowed because groups are stateful.

# ---- Network ACL on the public subnets: stateless, numbered, first match wins ----

resource "aws_network_acl" "public" {
  vpc_id     = data.aws_vpc.lab.id
  subnet_ids = data.aws_subnets.public.ids
  tags       = { Name = "lab-public-acl" }
}

resource "aws_network_acl_rule" "in_deny_blocked" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 50
  egress         = false
  rule_action    = "deny"
  protocol       = "-1"
  cidr_block     = var.blocked_cidr
}

resource "aws_network_acl_rule" "in_https" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = false
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# Practice only (CL-V4 without a certificate). Remove it when you serve HTTPS only.
resource "aws_network_acl_rule" "in_http" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 105
  egress         = false
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

# The rule people forget: replies come back on high ports. Without it, connections hang with no error.
resource "aws_network_acl_rule" "in_replies" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 110
  egress         = false
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "out_https" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 100
  egress         = true
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

# Replies to clients, and the load balancer's connections to the app servers on 8080.
resource "aws_network_acl_rule" "out_high_ports" {
  network_acl_id = aws_network_acl.public.id
  rule_number    = 110
  egress         = true
  rule_action    = "allow"
  protocol       = "tcp"
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}
# Everything else: the ACL's final rule (*) denies it.

output "security_groups" {
  value = {
    lb  = aws_security_group.lb.id
    app = aws_security_group.app.id
    db  = aws_security_group.db.id
  }
}
