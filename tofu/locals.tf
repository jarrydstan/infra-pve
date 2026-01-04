locals {
  merged_vms = {
    for name, vm in var.vms :
    name => {
      vm_id = vm.vm_id
      name  = vm.name

      node_name        = var.pve_node
      machine          = var.vm_base.machine
      operating_system = var.vm_base.operating_system
      agent            = var.vm_base.agent
      startup          = var.vm_base.startup
      tpm_state        = var.vm_base.tpm_state
      network_device   = var.vm_base.network_device

      cpu = merge(
        var.vm_base.cpu,
        try(vm.cpu, {})
      )

      memory = merge(
        var.vm_base.memory,
        try(vm.memory, {})
      )

      disk = merge(
        var.vm_base.disk,
        { import_from = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id },
        try(vm.disk, {})
      )

      initialization = merge(
        var.vm_base.initialization,
        {
          user_data_file_id = proxmox_virtual_environment_file.ubuntu-cloud-init.id
        }
      )
    }
  }
  gitlab_runners = {
    for name, vm in proxmox_virtual_environment_vm.gitlab-runner :
    name => {
      hostname = name
      ipv4     = vm.ipv4_addresses[1]
      ipv6     = vm.ipv6_addresses[1]
      role     = vm.tags
    }
  }
}
