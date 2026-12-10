# CL-V2: a VPC in two zones, with two public and two private subnets.
# The NAT gateway is off unless create_nat_gateway = true: it charges by the hour.
# Apply:   tofu init && tofu apply -var-file=example.tfvars
# Destroy: tofu destroy -var-file=example.tfvars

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
  description = "The AWS region to build in"
  type        = string
  default     = "eu-west-1"
}

variable "owner" {
  description = "Who to ask about these resources (tagged on every one)"
  type        = string
}

variable "delete_by" {
  description = "When these resources should be gone, as YYYY-MM-DD (tagged on every one)"
  type        = string
}

variable "vpc_cidr" {
  description = "The VPC's address range; pick one that doesn't clash with your home or office network"
  type        = string
  default     = "10.20.0.0/16"
}

variable "create_nat_gateway" {
  description = "Give the private subnets a way out to the internet. Charges by the hour, and per GB."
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

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

resource "aws_vpc" "lab" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "lab-network" }
}

# Public: 10.20.0.0/24 and 10.20.1.0/24. Things the internet must reach, such as load balancers.
resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.lab.id
  availability_zone       = local.azs[count.index]
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  map_public_ip_on_launch = false
  tags                    = { Name = "lab-public-${local.azs[count.index]}", Tier = "public" }
}

# Private: 10.20.10.0/24 and 10.20.11.0/24. Servers, cluster nodes and databases.
resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.lab.id
  availability_zone = local.azs[count.index]
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 10 + count.index)
  tags              = { Name = "lab-private-${local.azs[count.index]}", Tier = "private" }
}

resource "aws_internet_gateway" "lab" {
  vpc_id = aws_vpc.lab.id
  tags   = { Name = "lab-igw" }
}

# Public route table: internet traffic goes to the internet gateway, both ways.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab.id
  tags   = { Name = "lab-public" }

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.lab.id
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Private route table: no route to the internet, unless the NAT gateway is on.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab.id
  tags   = { Name = "lab-private" }
}

resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

resource "aws_eip" "nat" {
  count  = var.create_nat_gateway ? 1 : 0
  domain = "vpc"
  tags   = { Name = "lab-nat" }
}

# One NAT gateway, in the first zone, to keep practice cheap. Production uses one per zone,
# so private subnets keep their way out when a zone fails.
resource "aws_nat_gateway" "lab" {
  count         = var.create_nat_gateway ? 1 : 0
  allocation_id = aws_eip.nat[0].id
  subnet_id     = aws_subnet.public[0].id
  tags          = { Name = "lab-nat" }
  depends_on    = [aws_internet_gateway.lab]
}

resource "aws_route" "private_out" {
  count                  = var.create_nat_gateway ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.lab[0].id
}

output "vpc_id" {
  value = aws_vpc.lab.id
}

output "zones" {
  value = local.azs
}

output "public_subnets" {
  value = { for s in aws_subnet.public : s.availability_zone => s.cidr_block }
}

output "private_subnets" {
  value = { for s in aws_subnet.private : s.availability_zone => s.cidr_block }
}

output "nat_gateway" {
  value = var.create_nat_gateway ? "on: charging by the hour" : "off"
}
