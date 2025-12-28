output "deploy_private_keys" {
  value = {
    for name, key in tls_private_key.deploy :
    name => key.private_key_openssh
  }
  sensitive = true
}
output "gitlab_runners" {
  value = {
    for name, vm in proxmox_virtual_environment_vm.gitlab_runner :
    name => {
      hostname = name
      ipv4     = vm.ipv4_addresses[0]
      ipv6     = vm.ipv6_addresses[0]
      role     = vm.tags[0]
    }
  }
}
resource "local_file" "ansible_inventory" {
  filename = "${path.root}/../ansible/inventory/hosts.ini"

  content = templatefile(
    "${path.module}/inventory/hosts.ini.tftpl",
    {
      vms = var.vms
    }
  )
}
