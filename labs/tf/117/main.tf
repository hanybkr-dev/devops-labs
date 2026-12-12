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
  value     = length(nonsensitive(var.db_password))
  sensitive = false
}

output "password_raw" {
  value     = var.db_password
  sensitive = true
}

output "key_fingerprint" {
  value = tls_private_key.app.public_key_fingerprint_sha256
}
