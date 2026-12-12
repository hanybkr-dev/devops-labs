output "name_used" {
  value = var.name
}

output "file" {
  value = local_file.config.filename
}
