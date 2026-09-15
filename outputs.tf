output "bastion_public_ip" {
  description = "Public IP of the bastion host — use this to SSH in"
  value       = module.bastion.bastion_public_ip
}

output "bastion_instance_id" {
  description = "Instance ID of the bastion host"
  value       = module.bastion.bastion_instance_id
}

output "bastion_security_group_id" {
  description = "Security group ID of the bastion host"
  value       = module.bastion.bastion_sg_id
}

output "web_server_instance_id" {
  description = "Instance ID of the web server (VM in private subnet)"
  value       = module.vm.instance_id
}

output "web_server_private_ip" {
  description = "Private IP of the web server"
  value       = module.vm.private_ip
}

output "web_server_public_ip" {
  description = "Public IP of the web server — always empty since it is in a private subnet"
  value       = module.vm.public_ip
}

output "vpc_id" {
  description = "ID of the VPC (created or pre-existing)"
  value       = local.vpc_data.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = local.vpc_data.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = local.vpc_data.private_subnet_id
}
