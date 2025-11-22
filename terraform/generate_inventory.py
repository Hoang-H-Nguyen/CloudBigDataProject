#!/usr/bin/env python3
import json
import os

# Paths
terraform_output_path = "tf_outputs.json"
ansible_inventory_path = "../ansible/inventory.ini"

# Load Terraform outputs
with open(terraform_output_path) as f:
    o = json.load(f)

master = o['master_ip']['value']
workers = o['worker_ips']['value']
edge = o['edge_ip']['value']

# Build inventory content
lines = []
lines.append("[master]")
lines.append(master)
lines.append("")

lines.append("[workers]")
for w in workers:
    lines.append(w)
lines.append("")

lines.append("[edge]")
lines.append(edge)
lines.append("")

# Add all:vars
lines.append("[all:vars]")
lines.append("ansible_user=hoang")
lines.append("ansible_ssh_private_key_file=/home/hoang/.ssh/id_rsa")
lines.append("ansible_ssh_common_args='-o StrictHostKeyChecking=no'")
lines.append("")

# Write to ansible/inventory.ini
with open(ansible_inventory_path, "w") as inv:
    inv.write("\n".join(lines))

print(f"inventory.ini generated successfully at: {ansible_inventory_path}")

