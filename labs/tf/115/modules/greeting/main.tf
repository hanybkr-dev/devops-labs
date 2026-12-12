terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "greeting" {
  filename = "${var.out_dir}/hello-${var.name}.txt"
  content  = "مرحبا ${var.name} — الملف ده جاي من موديول\n"
}
