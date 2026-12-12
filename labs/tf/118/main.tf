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
