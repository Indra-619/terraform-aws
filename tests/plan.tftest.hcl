mock_provider "aws" {
  override_data {
    target = data.aws_caller_identity.current
    values = { arn = "arn:aws:iam::123456789012:user/x" }
  }
  override_data {
    target = module.bastion.data.aws_iam_policy_document.bastion_assume_role
    values = { json = "{}" }
  }
  override_data {
    target = module.vm.data.aws_iam_policy_document.vm_assume_role
    values = { json = "{}" }
  }
}
variables {
  project_name = "demo"
  environment  = "dev"
}
run "new_vpc" {
  command = plan
  variables { create_vpc = true }
}
run "existing_vpc" {
  command = plan
  variables { create_vpc = false }
  override_data {
    target = module.vpc[0].data.aws_subnets.public
    values = { ids = ["subnet-pub"] }
  }
  override_data {
    target = module.vpc[0].data.aws_subnets.private
    values = { ids = ["subnet-priv"] }
  }
}
run "defaults_closed" {
  command = plan
  variables { create_vpc = true }
}
run "opened_with_nat" {
  command = plan
  variables {
    create_vpc         = true
    enable_nat_gateway = true
    bastion_ssh_cidrs  = ["203.0.113.10/32"]
    web_ingress_cidrs  = ["10.0.0.0/16"]
  }
}
run "reject_world_ssh" {
  command = plan
  variables {
    create_vpc        = true
    bastion_ssh_cidrs = ["0.0.0.0/0"]
  }
  expect_failures = [var.bastion_ssh_cidrs]
}

run "reject_split_world_ssh" {
  command = plan
  variables {
    create_vpc        = true
    bastion_ssh_cidrs = ["0.0.0.0/1", "128.0.0.0/1"]
  }
  expect_failures = [var.bastion_ssh_cidrs]
}
