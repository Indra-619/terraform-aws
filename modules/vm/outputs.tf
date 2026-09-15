output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.this.id
}

output "private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.this.private_ip
}

output "public_ip" {
  description = "Public IP address — empty for private-subnet instances"
  value       = aws_instance.this.public_ip
}

output "security_group_id" {
  description = "ID of the VM security group"
  value       = aws_security_group.vm_sg.id
}
