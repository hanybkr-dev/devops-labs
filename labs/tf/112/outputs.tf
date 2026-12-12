output "file_path" {
  value = local_file.greeting.filename
}

output "file_hash" {
  value = local_file.greeting.content_md5
}
