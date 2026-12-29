output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.private.id

  # Instances must boot after outbound routing exists, or user_data fails.
  depends_on = [aws_route.private_nat, aws_route_table_association.private]
}

output "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID (via SSM)"
  value       = data.aws_ssm_parameter.ubuntu_ami.value
}

output "availability_zone" {
  description = "AZ of the subnets"
  value       = aws_subnet.public.availability_zone
}
