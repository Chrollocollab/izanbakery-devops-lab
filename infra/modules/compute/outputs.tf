# One entry per server: name => { public_ip, role }. Ansible's inventory is built from this
output "servers" {
  value = {
    for name, inst in aws_instance.server :
    name => {
      public_ip = inst.public_ip
      role      = var.servers[name]
    }
  }
}