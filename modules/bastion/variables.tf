variable "name_prefix" {
  description = "Prefix for bastion resource names"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the bastion instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the bastion"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "VPC ID where the bastion will be deployed"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID for the bastion (must have MapPublicIpOnLaunch = true)"
  type        = string
}

variable "tags" {
  description = "Map of tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "user_data" {
  description = "User data script — installs/configures SSM agent on first boot"
  type        = string
  default     = <<-EOF
              #!/bin/bash
              set -e
              # Install or ensure SSM agent is present (Ubuntu)
              if ! dpkg -l amazon-ssm-agent >/dev/null 2>&1; then
                curl -s https://s3.amazonaws.com/ec2-downloads-windows/SSMAgent/latest/debian_amd64/amazon-ssm-agent.deb -o /tmp/ssm-agent.deb
                dpkg -i /tmp/ssm-agent.deb || true
                rm -f /tmp/ssm-agent.deb
              fi
              systemctl enable amazon-ssm-agent 2>/dev/null || true
              systemctl start amazon-ssm-agent  2>/dev/null || true
              EOF
}

variable "ssh_ingress_cidrs" {
  description = "CIDRs allowed to SSH to the bastion. Empty means no SSH from outside"
  type        = list(string)
  default     = []
}

variable "key_name" {
  description = "Existing EC2 key pair name. Null means no SSH key"
  type        = string
  default     = null
}
