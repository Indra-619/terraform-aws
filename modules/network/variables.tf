variable "project_name" {
  description = "Project name — used in resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name — used in resource naming and tags"
  type        = string
}

variable "aws_region" {
  description = "AWS region (e.g. us-east-1)"
  type        = string
}

variable "availability_zone" {
  description = "AZ suffix (e.g. 'a' for us-east-1a)"
  type        = string
  default     = "a"
}
