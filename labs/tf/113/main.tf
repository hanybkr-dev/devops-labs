terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "config" {
  filename = "${path.module}/config-${var.environment}.txt"
  content  = "name=${var.name}\nenvironment=${var.environment}\n"
}
