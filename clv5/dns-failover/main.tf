# CL-V5: DNS failover between two regions with Route 53.
# Needs a domain with a Route 53 hosted zone, and the service running in two regions:
# for example, the CL-V4 load balancer applied once in each region. Pass their DNS names.
#   app.<domain> -> primary while its health check passes; secondary when it fails 3 times in a row
# Timings: checks every 30 s, 3 failures (about 90 s), then a 60-second TTL (about 60 s more).
# CNAME records are used so the TTL is visible; alias records take their TTL from the target.

terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}

variable "owner" {
  type = string
}

variable "delete_by" {
  type = string
}

variable "domain" {
  description = "Your domain, with a public hosted zone in Route 53, e.g. example.com"
  type        = string
}

variable "record_name" {
  description = "The service's name under the domain"
  type        = string
  default     = "app"
}

variable "primary_endpoint" {
  description = "The primary region's load balancer DNS name"
  type        = string
}

variable "secondary_endpoint" {
  description = "The secondary region's load balancer DNS name"
  type        = string
}

variable "health_check_protocol" {
  description = "HTTP for the practice load balancer, HTTPS once it has a certificate"
  type        = string
  default     = "HTTP"
}

variable "ttl" {
  description = "Seconds resolvers may cache the answer. Keep it short on failover records."
  type        = number
  default     = 60
}

# Route 53 is global; health checks and records don't belong to a region.
provider "aws" {
  region = "us-east-1"
  default_tags {
    tags = {
      Project  = "cloud-lab"
      Owner    = var.owner
      DeleteBy = var.delete_by
    }
  }
}

data "aws_route53_zone" "main" {
  name         = var.domain
  private_zone = false
}

# Health checkers in several locations ask the primary's /healthz.
resource "aws_route53_health_check" "primary" {
  fqdn              = var.primary_endpoint
  type              = var.health_check_protocol
  port              = var.health_check_protocol == "HTTPS" ? 443 : 80
  resource_path     = "/healthz"
  request_interval  = 30
  failure_threshold = 3
  tags              = { Name = "lab-primary-healthz" }
}

resource "aws_route53_record" "primary" {
  zone_id         = data.aws_route53_zone.main.zone_id
  name            = "${var.record_name}.${var.domain}"
  type            = "CNAME"
  ttl             = var.ttl
  records         = [var.primary_endpoint]
  set_identifier  = "primary"
  health_check_id = aws_route53_health_check.primary.id

  failover_routing_policy {
    type = "PRIMARY"
  }
}

resource "aws_route53_record" "secondary" {
  zone_id        = data.aws_route53_zone.main.zone_id
  name           = "${var.record_name}.${var.domain}"
  type           = "CNAME"
  ttl            = var.ttl
  records        = [var.secondary_endpoint]
  set_identifier = "secondary"

  failover_routing_policy {
    type = "SECONDARY"
  }
}

output "name" {
  value = "${var.record_name}.${var.domain}"
}

output "health_check_id" {
  value = aws_route53_health_check.primary.id
}
