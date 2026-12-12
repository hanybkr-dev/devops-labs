#!/bin/bash
set -e
mkdir -p labs/tf/111 labs/tf/112 labs/tf/113 labs/tf/114

cat > labs/tf/111/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "out" {
  filename = "${path.module}/out.txt"
  content  = "terraform works\n"
}
EOF

cat > labs/tf/112/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "greeting" {
  filename = "${path.module}/greeting.txt"
  content  = "أهلاً ${var.name} — البنية دي اتعملت بالكود\n"
}
EOF

cat > labs/tf/112/variables.tf <<'EOF'
variable "name" {
  description = "اسم الشخص اللي هيظهر في الملف"
  type        = string
  default     = "يا هاني"
}
EOF

cat > labs/tf/112/outputs.tf <<'EOF'
output "file_path" {
  value = local_file.greeting.filename
}

output "file_hash" {
  value = local_file.greeting.content_md5
}
EOF

cat > labs/tf/113/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "config" {
  filename = "${path.module}/config-${var.environment}.txt"
  content  = "name=${var.name}\nenvironment=${var.environment}\n"
}
EOF

cat > labs/tf/113/variables.tf <<'EOF'
variable "name" {
  description = "الاسم"
  type        = string
  default     = "default-name"

  validation {
    condition     = length(var.name) >= 3
    error_message = "الاسم لازم 3 حروف على الأقل."
  }
}

variable "environment" {
  description = "البيئة"
  type        = string
  default     = "dev"
}
EOF

cat > labs/tf/113/outputs.tf <<'EOF'
output "name_used" {
  value = var.name
}

output "file" {
  value = local_file.config.filename
}
EOF

cat > labs/tf/113/terraform.tfvars <<'EOF'
name        = "Hany-from-tfvars"
environment = "prod"
EOF

cat > labs/tf/114/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "a" {
  filename = "${path.module}/managed.txt"
  content  = "managed by terraform\n"
}

resource "local_file" "b" {
  filename = "${path.module}/second.txt"
  content  = "second file\n"
}
EOF

mkdir -p labs/tf/115/modules/greeting labs/tf/116 labs/tf/117 labs/tf/118/modules/app

cat > labs/tf/115/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

module "greeting" {
  source = "./modules/greeting"

  name    = "Hany"
  out_dir = path.module
}

output "module_file" {
  value = module.greeting.file_path
}
EOF

cat > labs/tf/115/modules/greeting/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "greeting" {
  filename = "${var.out_dir}/hello-${var.name}.txt"
  content  = "مرحبا ${var.name} — الملف ده جاي من موديول\n"
}
EOF

cat > labs/tf/115/modules/greeting/variables.tf <<'EOF'
variable "name" {
  type = string
}

variable "out_dir" {
  type = string
}
EOF

cat > labs/tf/115/modules/greeting/outputs.tf <<'EOF'
output "file_path" {
  value = local_file.greeting.filename
}
EOF

cat > labs/tf/116/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

variable "servers" {
  type    = list(string)
  default = ["web1", "web2", "web3"]
}

variable "environments" {
  type    = set(string)
  default = ["dev", "prod"]
}

resource "local_file" "servers" {
  count    = length(var.servers)
  filename = "${path.module}/server-${var.servers[count.index]}.txt"
  content  = "server ${var.servers[count.index]}\n"
}

resource "local_file" "envs" {
  for_each = var.environments
  filename = "${path.module}/env-${each.key}.txt"
  content  = "environment ${each.key}\n"
}
EOF

cat > labs/tf/117/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
    tls   = { source = "hashicorp/tls", version = "~> 4.0" }
  }
}

variable "db_password" {
  type      = string
  default   = "super-secret-demo"
  sensitive = true
}

resource "tls_private_key" "app" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "local_sensitive_file" "secret" {
  filename = "${path.module}/secret.txt"
  content  = "db_password=${var.db_password}\n"
}

resource "local_file" "public_key" {
  filename = "${path.module}/app-key.pub"
  content  = tls_private_key.app.public_key_openssh
}

output "password_length" {
  value     = length(var.db_password)
  sensitive = false
}

output "password_raw" {
  value     = var.db_password
  sensitive = true
}

output "key_fingerprint" {
  value = tls_private_key.app.public_key_fingerprint_sha256
}
EOF

cat > labs/tf/118/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

variable "project" {
  type    = string
  default = "devops"
}

variable "services" {
  type    = list(string)
  default = ["web", "api", "worker"]
}

module "app" {
  source = "./modules/app"

  project  = var.project
  services = var.services
  out_dir  = path.module
}

output "files" {
  value = module.app.files
}

output "count_of_files" {
  value = length(module.app.files)
}
EOF

cat > labs/tf/118/modules/app/main.tf <<'EOF'
terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "service" {
  for_each = toset(var.services)
  filename = "${var.out_dir}/${var.project}-${each.key}.conf"
  content  = "project=${var.project}\nservice=${each.key}\n"
}

resource "local_file" "manifest" {
  filename = "${var.out_dir}/${var.project}-manifest.txt"
  content  = "project=${var.project}\nservices=${join(",", var.services)}\n"
  depends_on = [local_file.service]
}
EOF

cat > labs/tf/118/modules/app/variables.tf <<'EOF'
variable "project" {
  type = string
}

variable "services" {
  type = list(string)
}

variable "out_dir" {
  type = string
}
EOF

cat > labs/tf/118/modules/app/outputs.tf <<'EOF'
output "files" {
  value = concat([for f in local_file.service : f.filename], [local_file.manifest.filename])
}
EOF

ls -R labs/tf

git config user.name "lab-runner"
git config user.email "lab-runner@users.noreply.github.com"
git add labs/tf
git commit -m "Add terraform lab files for lessons 111-114" || echo "nothing to commit"
for i in 1 2 3 4 5; do
  git pull --rebase --autostash origin main && git push && break
  echo "push attempt $i failed, retrying"
  sleep 5
done
