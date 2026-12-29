variable "name_prefix" {
  description = "Prefix for VM resource names"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_id" {
  description = "Private subnet ID for the VM"
  type        = string
}

variable "bastion_sg_id" {
  description = "Bastion security group ID — VM SG will allow SSH only from here"
  type        = string
}

variable "extra_security_group_ids" {
  description = "Additional security group IDs to attach to the instance"
  type        = list(string)
  default     = []
}

variable "root_volume_size" {
  description = "Root volume size in GB"
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Root volume type (e.g. gp3)"
  type        = string
  default     = "gp3"
}

variable "tags" {
  description = "Map of tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "user_data" {
  description = <<-EOT
    User data script. Default installs and starts nginx idempotently:
    skips apt-get if nginx is already installed.
  EOT
  type        = string
  default     = <<-EOF
              #!/bin/bash
              set -e
              if ! dpkg -l nginx >/dev/null 2>&1; then
                apt-get update -y
                apt-get install -y nginx
              fi
              systemctl enable nginx 2>/dev/null || true
              systemctl start nginx  2>/dev/null || true
              EOF
}

variable "web_ingress_cidrs" {
  description = "CIDRs allowed to reach HTTP/HTTPS on the VM. Empty means closed"
  type        = list(string)
  default     = []
}

variable "key_name" {
  description = "Existing EC2 key pair name. Null means no SSH key"
  type        = string
  default     = null
}
