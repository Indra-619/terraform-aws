variable "project_name" {
  description = "Name of the project — used in resource naming and tags"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. dev, staging, prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "create_vpc" {
  description = "Set to true to create a new VPC via modules/network. Set to false to use existing VPC via modules/vpc data sources"
  type        = bool
  default     = false
}

variable "availability_zone" {
  description = "Availability zone suffix for single-AZ deployments (e.g. 'a' for us-east-1a)"
  type        = string
  default     = "a"
}

variable "bastion_ssh_cidrs" {
  description = "CIDRs allowed to SSH to the bastion, e.g. [\"203.0.113.10/32\"]. Empty means SSM only"
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.bastion_ssh_cidrs, "0.0.0.0/0")
    error_message = "Do not open SSH to 0.0.0.0/0."
  }
}

variable "web_ingress_cidrs" {
  description = "CIDRs allowed to reach HTTP/HTTPS on the private VM"
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Create a NAT Gateway for the private subnet (only when create_vpc = true). Billed by AWS"
  type        = bool
  default     = false
}
