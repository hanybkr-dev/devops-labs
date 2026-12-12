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
