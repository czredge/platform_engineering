# CL-V4: an application load balancer in the public subnets, in front of one small server
# in each zone's private subnet. Apply clv2 (network) and clv3/access (groups) first.
# The servers run a tiny Python app from user data, so they need no internet access.
# Without certificate_arn: plain HTTP on port 80, for practice only.
# With certificate_arn:    HTTPS on 443, and HTTP redirects to it.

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

variable "instance_type" {
  description = "Check which size your free offer covers"
  type        = string
  default     = "t3.micro"
}

variable "certificate_arn" {
  description = "An ACM certificate for your domain, validated through DNS. Empty: plain HTTP for practice."
  type        = string
  default     = ""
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

locals {
  https = var.certificate_arn != ""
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

data "aws_subnet" "private" {
  count  = 2
  vpc_id = data.aws_vpc.lab.id
  filter {
    name   = "tag:Tier"
    values = ["private"]
  }
  filter {
    name   = "cidr-block"
    values = [cidrsubnet(data.aws_vpc.lab.cidr_block, 8, 10 + count.index)]
  }
}

data "aws_security_group" "lb" {
  vpc_id = data.aws_vpc.lab.id
  name   = "lab-lb"
}

data "aws_security_group" "app" {
  vpc_id = data.aws_vpc.lab.id
  name   = "lab-app"
}

# The current Amazon Linux 2023 image; it has python3.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "web" {
  count                  = 2
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnet.private[count.index].id
  vpc_security_group_ids = [data.aws_security_group.app.id]

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  user_data = <<-EOT
    #!/bin/bash
    cat > /opt/app.py <<'PY'
    import socket
    from http.server import BaseHTTPRequestHandler, HTTPServer

    NAME = socket.gethostname()

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            body = b"ok\n" if self.path == "/healthz" else f"hello from {NAME}\n".encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(body)

    HTTPServer(("", 8080), Handler).serve_forever()
    PY
    systemd-run --unit=lab-app python3 /opt/app.py
  EOT

  tags = { Name = "lab-web-${data.aws_subnet.private[count.index].availability_zone}" }
}

resource "aws_lb" "web" {
  name               = "lab-web"
  load_balancer_type = "application"
  internal           = false
  subnets            = data.aws_subnets.public.ids
  security_groups    = [data.aws_security_group.lb.id]
}

resource "aws_lb_target_group" "web" {
  name     = "lab-web"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.lab.id

  health_check {
    path                = "/healthz"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count            = 2
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web[count.index].id
  port             = 8080
}

# Practice: plain HTTP, forwarded to the servers.
resource "aws_lb_listener" "http" {
  count             = local.https ? 0 : 1
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# With a certificate: HTTP only redirects to HTTPS.
resource "aws_lb_listener" "redirect" {
  count             = local.https ? 1 : 0
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https" {
  count             = local.https ? 1 : 0
  load_balancer_arn = aws_lb.web.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

output "url" {
  value = "${local.https ? "https" : "http"}://${aws_lb.web.dns_name}/"
}

output "servers" {
  value = { for i in aws_instance.web : i.tags["Name"] => i.id }
}
