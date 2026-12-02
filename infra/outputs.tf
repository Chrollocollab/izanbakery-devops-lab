# --- Outputs: values printed after apply (later: EC2 IP for Ansible) ---
output "account_id" {
  value = data.aws_caller_identity.me.account_id
}

output "whoami" {
  value = data.aws_caller_identity.me.arn
}

# Print the real ID AWS gives the VPC (vpc-0abc...), read back from state
output "vpc_id" {
  value = module.network.vpc_id
}

# Print the subnet ID (the EC2 step needs it)
output "subnet_id" {
  value = module.network.public_subnet_id
}

# Print the public IP so you can SSH in (later: Ansible inventory in 07.1)
output "web_public_ip" {
  value = module.compute.public_ip
}