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

# The server
resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.key_name

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  # IMDSv2 only
  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "${var.name_prefix}-web-1"
  }
}
