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
