# -----------------------------------------------------------------------------
# modules/vpc — Data sources for existing VPC infrastructure
# -----------------------------------------------------------------------------
# Use this module when create_vpc = false in the root module.
# It looks up an existing VPC and subnets by tags, making it safe to run in
# shared AWS environments without modifying existing infrastructure.
#
# Required pre-existing resources tagged:
#   - VPC:  tag Environment = var.environment
#   - Public subnet:  tag Environment = var.environment AND tag Network = "public"
#   - Private subnet: tag Environment = var.environment AND tag Network = "private"
# -----------------------------------------------------------------------------

data "aws_vpc" "selected" {
  default = false

  filter {
    name   = "tag:Environment"
    values = [var.environment]
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  filter {
    name   = "tag:Network"
    values = ["public"]
  }
}

data "aws_subnet" "public_one" {
  id = tolist(data.aws_subnets.public.ids)[0]
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
  filter {
    name   = "tag:Network"
    values = ["private"]
  }
}

data "aws_subnet" "private_one" {
  id = tolist(data.aws_subnets.private.ids)[0]
}

# Canonical Ubuntu 22.04 LTS AMI via SSM Parameter Store — works in every region
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/22.04/stable/current/hvm-ebs/ami-id"
}
