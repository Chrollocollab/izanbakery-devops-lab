# Tell Terraform: these are the SAME resources, only their address changed.
# Terraform renames them in state instead of destroy + create.
moved {
  from = aws_vpc.main
  to   = module.network.aws_vpc.main
}

moved {
  from = aws_subnet.public
  to   = module.network.aws_subnet.public
}

moved {
  from = aws_internet_gateway.main
  to   = module.network.aws_internet_gateway.main
}

moved {
  from = aws_route_table.public
  to   = module.network.aws_route_table.public
}

moved {
  from = aws_route_table_association.public
  to   = module.network.aws_route_table_association.public
}

moved {
  from = aws_security_group.web
  to   = module.compute.aws_security_group.web
}

moved {
  from = aws_vpc_security_group_ingress_rule.ssh_me
  to   = module.compute.aws_vpc_security_group_ingress_rule.ssh_me
}

moved {
  from = aws_vpc_security_group_ingress_rule.http
  to   = module.compute.aws_vpc_security_group_ingress_rule.http
}

moved {
  from = aws_vpc_security_group_egress_rule.all_out
  to   = module.compute.aws_vpc_security_group_egress_rule.all_out
}

moved {
  from = aws_instance.web
  to   = module.compute.aws_instance.web
}