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
