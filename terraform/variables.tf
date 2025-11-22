variable "gcp_project" { default = "sparkproject-478110" }
variable "region" { default = "us-central1" }
variable "zone" { default = "us-central1-a" }
variable "network_name" { default = "spark-network" }
variable "subnet_cidr" { default = "10.10.0.0/24" }
variable "machine_type" { default = "e2-standard-2" } # chỉnh theo budget
variable "image_family" { default = "ubuntu-2204-lts" }
variable "num_workers" { default = 2 }
variable "ssh_pub_key" { description = "SSH public key string (user:ssh-rsa ...)" }

