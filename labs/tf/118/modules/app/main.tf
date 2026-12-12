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
