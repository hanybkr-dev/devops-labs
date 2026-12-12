output "files" {
  value = concat([for f in local_file.service : f.filename], [local_file.manifest.filename])
}
