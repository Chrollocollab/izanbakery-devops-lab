# --- Which Terraform and which plugins (providers) this code needs ---
terraform {
  required_version = ">= 1.10"

  required_providers {
    # AWS plugin (unchanged from before)
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    # Second plugin: Cloudflare (v5 = current major version)
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  # --- Where the STATE lives (not the resources) ---
  # Note: no variables allowed here; the backend is read before anything else
  backend "s3" {
    # The bucket you just made
    bucket = "labapp-tfstate-672027759958"
    # Path of the state file inside the bucket: one key per project/folder,
    # so several Terraform projects can share one bucket without overwriting each other
    key = "task-01-basics/terraform.tfstate"
    # The bucket's region
    region = "ap-southeast-2"
    # Ask S3 to encrypt the state object (it can contain secrets)
    encrypt = true
    # Native S3 locking: creates terraform.tfstate.tflock next to the state while
    # someone runs plan/apply; a second run fails instead of corrupting the state
    use_lockfile = true
  }
}

# --- How the AWS plugin logs in and where it works ---
# --- How the AWS plugin logs in and where it works ---
provider "aws" {
  # Sydney, the project's only region
  region = "ap-southeast-2"

  # Tags added to EVERY resource this code creates, so in the console you can
  # always tell Terraform-made things apart from hand-made ones (lab-*)
  default_tags {
    tags = {
      Project   = "labapp"
      ManagedBy = "terraform"
      # Which environment this belongs to (real teams tag dev / staging / prod)
      Environment = "lab"
    }
  }
}

# --- A data source: READ something that already exists, create nothing ---
# Asks AWS STS "who am I?" (same as: aws sts get-caller-identity)
data "aws_caller_identity" "me" {}

# --- Call the network module (like calling a function with arguments) ---
module "network" {
  # Where the module's code lives (local folder)
  source = "./modules/network"

  # Same values as before → same resources → no change in AWS
  name_prefix        = "tf"
  vpc_cidr           = "10.20.0.0/16"
  public_subnet_cidr = "10.20.1.0/24"
  availability_zone  = "ap-southeast-2a"
}

# --- Call the compute module; wire the network module's outputs into it ---
module "compute" {
  source = "./modules/compute"

  name_prefix = "tf"
  # Output of one module → input of another (this is how modules connect)
  vpc_id    = module.network.vpc_id
  subnet_id = module.network.public_subnet_id
  # Root variables (from terraform.tfvars / defaults) passed down
  my_ip_cidr    = var.my_ip_cidr
  instance_type = var.instance_type
  key_name      = var.key_name
  servers       = var.servers
}

