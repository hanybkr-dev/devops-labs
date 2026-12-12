terraform {
  required_providers {
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

resource "local_file" "out" {
  filename = "${path.module}/out.txt"
  content  = "terraform works\n"
}
