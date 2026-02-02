module "web_server" {
  source = "./modules/vm"

  name_prefix   = "${var.project_name}-${var.environment}-web"
  ami_id        = "ami-0c7217cdde317cfec" # Example AMI (Ubuntu 22.04 LTS us-east-1) - replace with valid one
  instance_type = "t3.micro"
  
  # These would typically come from a VPC module or data source
  # For this template, we'll need the user to provide them or use data sources
  vpc_id        = "vpc-12345678"      # REPLACE ME
  subnet_id     = "subnet-12345678"   # REPLACE ME

  tags = {
    Role = "WebServer"
  }
}

output "web_server_ip" {
  description = "Public IP of the web server"
  value       = module.web_server.public_ip
}
