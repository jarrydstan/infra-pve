output "deploy_private_keys" {
  value = tls_private_key.ubuntu_vm_key.private_key_openssh
  sensitive = true
}

