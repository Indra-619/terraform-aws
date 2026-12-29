# -----------------------------------------------------------------------------
# modules/bastion — Bastion host in the public subnet
# -----------------------------------------------------------------------------
# - Deployed in the public subnet so it is reachable from the internet.
# - No inbound port is open by default: connect through SSM Session Manager.
#   SSH is opened only for the CIDRs in var.ssh_ingress_cidrs.
# - IAM role attached with AmazonSSMManagedInstanceCore so you can connect
#   via Session Manager (browser-based) without any SSH key.
# - user_data ensures SSM agent is installed if missing on first boot.
# -----------------------------------------------------------------------------

resource "aws_security_group" "bastion_sg" {
  name_prefix = "${var.name_prefix}-sg-"
  description = "Security group for bastion host — SSM access, optional SSH from allowed CIDRs"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-sg" }
  )

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  for_each = toset(var.ssh_ingress_cidrs)

  security_group_id = aws_security_group.bastion_sg.id
  cidr_ipv4         = each.value
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
  description       = "Allow SSH from an approved CIDR"
}

# Outbound web access is required for package installs and the SSM endpoints,
# whose addresses are not fixed.
#trivy:ignore:AWS-0104
resource "aws_vpc_security_group_egress_rule" "allow_web_outbound" {
  for_each = toset(["80", "443"])

  security_group_id = aws_security_group.bastion_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = tonumber(each.value)
  ip_protocol       = "tcp"
  to_port           = tonumber(each.value)
  description       = "Allow outbound port ${each.value}"
}

# IAM role for SSM Session Manager access (no SSH key required)
data "aws_iam_policy_document" "bastion_assume_role" {
  statement {
    sid     = "BastionAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "bastion" {
  name               = "${var.name_prefix}-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.bastion_assume_role.json

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-ssm-role" }
  )
}

resource "aws_iam_role_policy_attachment" "bastion_ssm" {
  role       = aws_iam_role.bastion.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "bastion" {
  name = "${var.name_prefix}-profile"
  role = aws_iam_role.bastion.name

  tags = merge(
    var.tags,
    { Name = "${var.name_prefix}-profile" }
  )
}

resource "aws_instance" "bastion" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.public_subnet_id

  vpc_security_group_ids = [aws_security_group.bastion_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.bastion.name

  # Pass user_data script to install/configure SSM agent
  user_data = var.user_data

  key_name = var.key_name

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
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
