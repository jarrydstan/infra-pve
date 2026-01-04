resource "tls_private_key" "ubuntu_vm_key" {
  algorithm = "ED25519"
}
resource "local_file" "ubuntu-cloud-init-cfg" {
  content = templatefile("${path.module}/cloud-init/pve0.tftpl", {
    ssh_key            = tls_private_key.ubuntu_vm_key.public_key_openssh,
    domain             = var.vm_domain,
    tailscale_auth_key = var.tailscale_auth_key,
    password           = random_password.ubuntu_vm_password.bcrypt_hash,
    hostname           = var.vm_hostname
  })
  filename = "${path.module}/files/ubuntu-cloud-init.cfg"
}
resource "proxmox_virtual_environment_file" "ubuntu-cloud-init" {
  depends_on   = [local_file.ubuntu-cloud-init-cfg]
  node_name    = var.pve_node
  content_type = "snippets"
  datastore_id = "local"
  source_file {
    path      = local_file.ubuntu-cloud-init-cfg.filename
    file_name = "ubuntu-cloud-init.yml"
  }
}
resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = "local"
  node_name    = var.pve_node
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.qcow2"
}
resource "proxmox_virtual_environment_vm" "gitlab-runner" {
  for_each    = local.merged_vms
  vm_id       = each.value.vm_id
  name        = each.value.name
  description = "Managed by OpenTofu"
  tags = [
    "gitlab",
    "opentofu",
    "runner",
    "ubuntu"
  ]

  node_name = each.value.node_name
  machine   = each.value.machine

  operating_system {
    type = each.value.operating_system.type
  }
  agent {
    enabled = each.value.agent.enabled
  }
  startup {
    order      = each.value.startup.order
    up_delay   = each.value.startup.up_delay
    down_delay = each.value.startup.down_delay
  }
  cpu {
    cores = each.value.cpu.cores
    type  = each.value.cpu.type
  }
  memory {
    dedicated = each.value.memory.dedicated
  }
  disk {
    datastore_id = each.value.disk.datastore_id
    import_from  = each.value.disk.import_from
    interface    = each.value.disk.interface
    ssd          = each.value.disk.ssd
    size         = each.value.disk.size
  }
  initialization {
    # uncomment and specify the datastore for cloud-init disk if default `local-lvm` is not available
    datastore_id      = each.value.initialization.datastore_id
    interface         = each.value.initialization.interface
    user_data_file_id = each.value.initialization.user_data_file_id
    dns {
      servers = each.value.initialization.dns.servers
    }

    ip_config {
      ipv4 {
        address = each.value.initialization.ip_config.ipv4.address
      }
      ipv6 {
        address = each.value.initialization.ip_config.ipv6.address
      }
    }

  }
  network_device {
    bridge = each.value.network_device.bridge
  }

  tpm_state {
    datastore_id = each.value.tpm_state.datastore_id
    version      = each.value.tpm_state.version
  }

  serial_device {}
}
resource "local_file" "ansible_inventory" {
  filename = "${path.root}/../ansible/inventory/hosts.ini"

  content = templatefile(
    "${path.module}/inventory/hosts.ini.tftpl",
    {
      vms = local.gitlab_runners
      ubuntu_vm_key = local_sensitive_file.ubuntu_vm_key.filename
    }
  )
}
resource "local_sensitive_file" "ubuntu_vm_key" {
  content = tls_private_key.ubuntu_vm_key.private_key_openssh
  filename = pathexpand("~/.ssh/gitlab_runner_key")
}
resource "random_password" "ubuntu_vm_password" {
  length           = 16
  override_special = "_%@"
  special          = true
}

output "ubuntu_vm_password" {
  value     = random_password.ubuntu_vm_password.result
  sensitive = true
}
