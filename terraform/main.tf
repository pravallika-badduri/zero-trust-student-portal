terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "zero_trust_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "zero-trust-student-portal-vpc"
  }
}

# Public Subnet: Ingress Load Balancer / API Gateway only
resource "aws_subnet" "public_ingress" {
  vpc_id                  = aws_vpc.zero_trust_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-ingress-subnet"
  }
}

# Private Subnet: Kubernetes Compute Nodes
resource "aws_subnet" "private_compute" {
  vpc_id     = aws_vpc.zero_trust_vpc.id
  cidr_block = "10.0.10.0/24"

  tags = {
    Name = "private-k8s-compute-subnet"
  }
}

# Isolated Subnet: Database Tier (No Internet Route)
resource "aws_subnet" "isolated_data" {
  vpc_id     = aws_vpc.zero_trust_vpc.id
  cidr_block = "10.0.20.0/24"

  tags = {
    Name = "isolated-postgres-data-subnet"
  }
}