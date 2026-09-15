output "vpc_id" {
  description = "ID of the selected VPC"
  value       = data.aws_vpc.selected.id
}

output "public_subnet_id" {
  description = "ID of the first public subnet"
  value       = data.aws_subnet.public_one.id
}

output "private_subnet_id" {
  description = "ID of the first private subnet"
  value       = data.aws_subnet.private_one.id
}

output "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID (via SSM)"
  value       = data.aws_ssm_parameter.ubuntu_ami.value
}

output "availability_zone" {
  description = "AZ of the public subnet"
  value       = data.aws_subnet.public_one.availability_zone
}
