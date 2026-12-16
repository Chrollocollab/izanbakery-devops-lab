# Declares an input. The VALUE comes from terraform.tfvars (or a default).
variable "my_ip_cidr" {
  # Tell readers what this is for
  description = "My laptop's public IP in CIDR form, allowed to SSH in (e.g. 1.2.3.4/32)"
  # Only text is accepted
  type = string
  # Hide this value in plan/apply output (CI logs and PR comments are public)
  sensitive = true

  # Reject bad values BEFORE anything reaches AWS
  # can(cidrhost(...)) = "is this valid CIDR?"; endswith = must be a single address
  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0)) && endswith(var.my_ip_cidr, "/32")
    error_message = "my_ip_cidr must be a single IPv4 address ending in /32, e.g. 1.2.3.4/32."
  }
}

variable "instance_type" {
  description = "EC2 size (must be arm64/Graviton to match the Ubuntu arm64 AMI)"
  type        = string
  # A default = optional; used when tfvars doesn't set it
  default = "t4g.micro"
}

variable "key_name" {
  description = "Name of an EXISTING EC2 key pair for SSH"
  type        = string
  default     = "lab-key"
}

variable "cloudflare_zone_id" {
  description = "Zone ID of izanbakery.com (Cloudflare dashboard → Overview → API)"
  type        = string
}

# The fleet. Add or remove a line here = add or remove a server
variable "servers" {
  description = "Servers to build, name => role (role becomes the Ansible group)"
  type        = map(string)
  default = {
    "web-1"     = "web"
    "web-2"     = "web"
    "worker-1"  = "worker"
    "monitor-1" = "monitor"
  }
}
