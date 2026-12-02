# Inputs of the compute module (the caller passes these in)
variable "name_prefix" {
  description = "Prefix for Name tags, e.g. tf -> tf-web-1"
  type        = string
}

# Comes from the network module's output (the root wires them together)
variable "vpc_id" {
  description = "VPC to create the security group in"
  type        = string
}

variable "subnet_id" {
  description = "Subnet to launch the instance in"
  type        = string
}

variable "my_ip_cidr" {
  description = "Single IP allowed to SSH in, e.g. 1.2.3.4/32"
  type        = string
}

variable "instance_type" {
  description = "EC2 size (arm64/Graviton)"
  type        = string
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}
variable "servers" {
  description = "Servers to create, name => role (e.g. web-1 = web)"
  type        = map(string)
}
