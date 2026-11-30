variable "aws_region" {
  description = "AWS region for Zero-Trust VPC deployment"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the Zero-Trust VPC"
  type        = string
  default     = "10.0.0.0/16"
}