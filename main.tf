# -----------------------------------------------------------------------------
# Root module — orchestrates network/vpc, bastion, and vm modules
# -----------------------------------------------------------------------------
# Two modes controlled by var.create_vpc:
#
#  create_vpc = true
#    → modules/network creates a new VPC, subnets, IGW, and route tables.
#      Use this to stand up a complete, minimal VPC from scratch.
#
#  create_vpc = false (default)
#    → modules/vpc looks up existing VPC + subnets by the Environment tag.
#      Requires: VPC with tag Environment=<var.environment>,
#                one subnet tagged Network=public,
#                one subnet tagged Network=private.
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

locals {
  vpc_data = var.create_vpc ? {
    vpc_id            = module.network.vpc_id
    public_subnet_id  = module.network.public_subnet_id
    private_subnet_id = module.network.private_subnet_id
    ami_id            = module.network.ami_id
    availability_zone = module.network.availability_zone
    } : {
    vpc_id            = module.vpc.vpc_id
    public_subnet_id  = module.vpc.public_subnet_id
    private_subnet_id = module.vpc.private_subnet_id
    ami_id            = module.vpc.ami_id
    availability_zone = module.vpc.availability_zone
  }

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = data.aws_caller_identity.current.arn
  }
}

# Optional: create a fresh VPC (10.0.0.0/16) with public + private subnets
module "network" {
  source = "./modules/network"
  count  = var.create_vpc ? 1 : 0

  project_name      = var.project_name
  environment       = var.environment
  aws_region        = var.aws_region
  availability_zone = var.availability_zone
}

# Data sources: look up existing VPC + subnets by tag
module "vpc" {
  source = "./modules/vpc"
  count  = var.create_vpc ? 0 : 1

  environment = var.environment
}

# Bastion host — lives in the public subnet, reachable from the internet.
# SSH from 0.0.0.0/0 is intentional: the bastion is the designated entry point.
# IAM role with AmazonSSMManagedInstanceCore enables Session Manager access.
module "bastion" {
  source = "./modules/bastion"

  name_prefix      = "${var.project_name}-${var.environment}-bastion"
  ami_id           = local.vpc_data.ami_id
  instance_type    = "t3.micro"
  vpc_id           = local.vpc_data.vpc_id
  public_subnet_id = local.vpc_data.public_subnet_id
  tags             = local.common_tags
}

# Private VM — sits in the private subnet, SSH only from bastion.
# IAM role with AmazonSSMManagedInstanceCore enables Session Manager from AWS console.
module "vm" {
  source = "./modules/vm"

  name_prefix              = "${var.project_name}-${var.environment}-vm"
  ami_id                   = local.vpc_data.ami_id
  instance_type            = "t3.micro"
  vpc_id                   = local.vpc_data.vpc_id
  private_subnet_id        = local.vpc_data.private_subnet_id
  bastion_sg_id            = module.bastion.bastion_sg_id
  extra_security_group_ids = []
  root_volume_size         = 20
  root_volume_type         = "gp3"
  tags                     = local.common_tags
}
