#!/usr/bin/env bash
# Build the Ansible inventory from Terraform's "servers" output.
# Run it after every terraform apply (new servers = new IPs).

# Stop on any error, unset variable, or failure inside a pipe
set -euo pipefail

# Folder this script lives in (project/ansible), so it works from any directory
here="$(cd "$(dirname "$0")" && pwd)"

# 1) terraform -chdir=../infra output -json servers
#      → {"web-1":{"public_ip":"…","role":"web"}, …}
# 2) jq:
#      to_entries          → [{key:"web-1", value:{public_ip, role}}, …]
#      group_by(role)      → [[web-1, web-2], [worker-1]]
#      for each group      → "[web]", then "web-1 ansible_host=IP" per server, then a blank line
# 3) > inventory.ini       → write the result to the file
terraform -chdir="$here/../infra" output -json servers \
  | jq -r 'to_entries | group_by(.value.role) | .[] | "[\(.[0].value.role)]", (.[] | "\(.key) ansible_host=\(.value.public_ip)"), ""' \
  > "$here/inventory.ini"

# Show the result
cat "$here/inventory.ini"