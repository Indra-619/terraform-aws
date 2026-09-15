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
