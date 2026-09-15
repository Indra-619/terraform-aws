# -----------------------------------------------------------------------------
# modules/bastion — Bastion host in the public subnet
# -----------------------------------------------------------------------------
# - Deployed in the public subnet so it is reachable from the internet.
# - Security group allows SSH from 0.0.0.0/0 — this is intentional and justified:
#   a bastion host IS the internet-facing entry point; SSH key or SSM Session
#   Manager is the secondary control.
# - IAM role attached with AmazonSSMManagedInstanceCore so you can connect
#   via Session Manager (browser-based) without any SSH key.
# - user_data ensures SSM agent is installed if missing on first boot.
# -----------------------------------------------------------------------------

resource "aws_security_group" "bastion_sg" {
  name_prefix = "${var.name_prefix}-sg-"
  description = "Security group for bastion host — SSH from internet + SSM"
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
  security_group_id = aws_security_group.bastion_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
  description       = "Allow SSH from internet (bastion entry point)"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_outbound" {
  security_group_id = aws_security_group.bastion_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
  description       = "Allow all outbound"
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
