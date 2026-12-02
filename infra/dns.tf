# --- Cloudflare provider ---
# Empty block on purpose: it reads the token from the CLOUDFLARE_API_TOKEN env var,
# so the secret is never written in code, tfvars or (as an input) in state
provider "cloudflare" {}

# --- tf-lab.izanbakery.com → the Terraform-built EC2 ---
resource "cloudflare_dns_record" "tf_lab" {
  zone_id = var.cloudflare_zone_id
  # Full name (v5 provider stores the full name; a short "tf-lab" would show a diff every plan)
  name = "tf-lab.izanbakery.com"
  # A record = name → IPv4 address
  type = "A"
  # The EC2's IP straight from the compute module: rebuild the server → record follows
  content = module.compute.public_ip
  # 1 = "Auto" TTL in Cloudflare
  ttl =          1
  # Grey cloud (DNS only): dig returns the real EC2 IP, and nothing listens on 80/443
  # on tf-web-1 yet, so proxying would only give Cloudflare 52x errors
  proxied = false
  # Shows in the dashboard so nobody edits it by hand
  comment = "Managed by Terraform (modules/06-terraform/task-01-basics)"
}

output "tf_lab_fqdn" {
  value = cloudflare_dns_record.tf_lab.name
}
