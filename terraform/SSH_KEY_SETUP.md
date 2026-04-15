# SSH Public Key Configuration

## Cách sử dụng SSH key mà không hardcode trong terraform.tfvars

### Option 1: Sử dụng environment variable (Recommended)

```bash
# Export SSH public key vào environment variable
export TF_VAR_ssh_pub_key="your-username:ssh-rsa AAAA..."

# Sau đó chạy terraform như bình thường
terraform init
terraform apply
```

### Option 2: Tạo file tfvars riêng (không commit vào git)

1. Tạo file `terraform.tfvars` mới với nội dung:
```hcl
ssh_pub_key = "your-username:ssh-rsa AAAA..."
```

2. Thêm file này vào `.gitignore` để không bị commit:
```bash
echo "terraform.tfvars" >> .gitignore
```

3. Hoặc tạo file riêng như `local.tfvars`:
```bash
ssh_pub_key = "your-username:ssh-rsa AAAA..."
```

Và khi apply thì dùng:
```bash
terraform apply -var-file="local.tfvars"
```

### Option 3: Đọc từ file SSH key tự động

Tạo file `ssh_key.tf` trong thư mục terraform:

```hcl
variable "ssh_pub_key_file" {
  description = "Path to SSH public key file"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

locals {
  ssh_pub_key_content = fileexists(var.ssh_pub_key_file) ? file(var.ssh_pub_key_file) : ""
  ssh_username        = "ubuntu"  # hoặc username của bạn
  ssh_pub_key         = "${local.ssh_username}:${local.ssh_pub_key_content}"
}
```

Sau đó trong `main.tf`, thay đổi:
```hcl
metadata = {
  ssh-keys = local.ssh_pub_key
}
```

### Cách tạo SSH key nếu chưa có:

```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
# hoặc
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

Sau đó copy nội dung public key:
```bash
cat ~/.ssh/id_ed25519.pub
# hoặc
cat ~/.ssh/id_rsa.pub
```

### Lưu ý quan trọng:

1. **Không bao giờ commit SSH private key** vào git
2. File `terraform.tfvars` có chứa sensitive data nên được thêm vào `.gitignore`
3. Sử dụng environment variables là cách an toàn nhất cho CI/CD
4. Có thể sử dụng Terraform Cloud/Enterprise để quản lý secrets
