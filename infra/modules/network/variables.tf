# Inputs of the network module (the caller passes these in)
variable "name_prefix" {
  description = "Prefix for Name tags, e.g. tf -> tf-vpc"
  type        = string
}

variable "vpc_cidr" {
  description = "IP range of the whole VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "IP range of the public subnet (must be inside vpc_cidr)"
  type        = string
}

variable "availability_zone" {
  description = "AZ for the public subnet"
  type        = string
}