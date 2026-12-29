# -----------------------------------------------------------------------------
# modules/vm — Application server in a private subnet
# -----------------------------------------------------------------------------
# - Deployed in a private subnet with no direct internet access.
# - Security group allows SSH ONLY from the bastion security group
#   (NOT 0.0.0.0/0) — enforced by referencing var.bastion_sg_id.
# - HTTP/HTTPS are closed unless CIDRs are listed in var.web_ingress_cidrs.
# - IAM role with AmazonSSMManagedInstanceCore enables Session Manager
#   access from the AWS console, even from a private subnet.
# - user_data installs nginx idempotently (checks if already installed first).
# -----------------------------------------------------------------------------

resource "aws_security_group" "vm_sg" {
  name_prefix = "${var.name_prefix}-sg-"
  description = "Security group for private VM — SSH from bastion only, HTTP/S from allowed CIDRs"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-sg" }
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh_from_bastion" {
  security_group_id            = aws_security_group.vm_sg.id
  referenced_security_group_id = var.bastion_sg_id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
  description                  = "Allow SSH only from bastion host"
}

resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  for_each = toset(var.web_ingress_cidrs)

  security_group_id = aws_security_group.vm_sg.id
  cidr_ipv4         = each.value
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
  description       = "Allow HTTP from an approved CIDR"
}

resource "aws_vpc_security_group_ingress_rule" "allow_https" {
  for_each = toset(var.web_ingress_cidrs)

  security_group_id = aws_security_group.vm_sg.id
  cidr_ipv4         = each.value
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
  description       = "Allow HTTPS from an approved CIDR"
}

# Outbound web access is required for package installs and the SSM endpoints,
# whose addresses are not fixed.
#trivy:ignore:AWS-0104
resource "aws_vpc_security_group_egress_rule" "allow_web_outbound" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.vm_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = tonumber(each.value)
  ip_protocol       = "tcp"
  to_port           = tonumber(each.value)
  description       = "Allow outbound port ${each.value}"
}

# Egress on the bastion side for SSH to this VM
resource "aws_vpc_security_group_egress_rule" "bastion_to_vm_ssh" {
  security_group_id            = var.bastion_sg_id
  referenced_security_group_id = aws_security_group.vm_sg.id
  from_port                    = 22
  ip_protocol                  = "tcp"
  to_port                      = 22
  description                  = "Allow SSH from bastion to the VM"
}

# IAM role for SSM Session Manager (works from private subnets via VPC endpoint)
data "aws_iam_policy_document" "vm_assume_role" {
  statement {
    sid     = "VmAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "vm" {
  name               = "${var.name_prefix}-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.vm_assume_role.json

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-ssm-role" }
  )
}

resource "aws_iam_role_policy_attachment" "vm_ssm" {
  role       = aws_iam_role.vm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "vm" {
  name = "${var.name_prefix}-profile"
  role = aws_iam_role.vm.name

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-profile" }
  )
}

resource "aws_instance" "this" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.private_subnet_id

  associate_public_ip_address = false

  vpc_security_group_ids = concat([aws_security_group.vm_sg.id], var.extra_security_group_ids)
  iam_instance_profile   = aws_iam_instance_profile.vm.name

  user_data = var.user_data

  key_name = var.key_name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    encrypted   = true
    tags = merge(
      var.tags,
      { Name = "${var.name_prefix}-root-volume" }
    )
  }

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}" }
  )
}
