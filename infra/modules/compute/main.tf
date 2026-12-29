# --- Firewall for the web server ---
resource "aws_security_group" "web" {
  name        = "${var.name_prefix}-web-sg"
  description = "Web server: SSH from my IP, HTTP from anywhere"
  # Was module.network.vpc_id; inside this module it's just an input
  vpc_id = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-web-sg"
  }
}

# SSH only from my IP
resource "aws_vpc_security_group_ingress_rule" "ssh_me" {
  security_group_id = aws_security_group.web.id
  description       = "SSH from my IP only"
  cidr_ipv4         = var.my_ip_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# HTTP from anywhere
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web.id
  description       = "HTTP from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

# Postgres + Redis between OUR servers only.
# Source = this same SG: any instance that has it may connect (IPs can change, membership doesn't)
resource "aws_vpc_security_group_ingress_rule" "internal" {
  # One rule per entry: each.key = name, each.value = port
  for_each = {
    postgres      = 5432
    redis         = 6379
    node_exporter = 9100
    cadvisor      = 8081
    nginxlog      = 4040
    loki          = 3100
  }

  security_group_id = aws_security_group.web.id
  description       = "${each.key} from servers in this SG"
  # Instead of cidr_ipv4: reference a security group (here: itself)
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = each.value
  to_port                      = each.value
}

# All outbound (Terraform doesn't add it by default)
resource "aws_vpc_security_group_egress_rule" "all_out" {
  security_group_id = aws_security_group.web.id
  description       = "All outbound"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Newest official Ubuntu 26.04 arm64 image
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-resolute-26.04-arm64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["arm64"]
  }
}

# The servers: one aws_instance per entry in var.servers
resource "aws_instance" "server" {
  # Loop over the map. each.key = "web-1", each.value = "web"
  for_each = var.servers

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = each.value == "monitor" ? "t4g.small" : var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.key_name

  root_block_device {
    volume_size = each.value == "monitor" ? 16 : 8
    volume_type = "gp3"
    encrypted   = true
  }

  # IMDSv2 only
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    # tf-web-1, tf-web-2, tf-worker-1
    Name = "${var.name_prefix}-${each.key}"
    # Ansible will group hosts by this (web / worker)
    Role = each.value
  }

  # Don't replace running servers just because Canonical released a newer AMI.
  # New AMIs apply only to NEW servers (or a deliberate -replace), not on every apply.
  lifecycle {
    ignore_changes = [ami]
  }
}
