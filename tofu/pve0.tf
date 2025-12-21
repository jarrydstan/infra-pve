
# Create a local copy of the file, to transfer to Proxmox
resource "local_file" "ubuntu-cloud-init-cfg" {
  content = templatefile("${path.module}/cloud-init/pve0.tftpl", {
    ssh_key            = file("~/.ssh/id_ed25519.pub"),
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
  depends_on  = [proxmox_virtual_environment_file.ubuntu-cloud-init, proxmox_virtual_environment_download_file.ubuntu_cloud_image]
  name        = var.vm_hostname
  description = "Managed by OpenTofu"
  tags = [
    "gitlab",
    "opentofu",
    "runner",
    "ubuntu"
  ]
  node_name = var.pve_node
  vm_id     = 2001
  machine   = "q35"

  operating_system {
    type = "l26"
  }
  agent {
    enabled = true
  }
  startup {
    order      = "3"
    up_delay   = "10"
    down_delay = "20"
  }
  cpu {
    cores = 2
    type  = "host"
  }
  memory {
    dedicated = 2048
    floating  = 2048
  }
  disk {
    datastore_id = "local-zfs"
    import_from  = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id
    interface    = "scsi0"
    ssd          = true
    size         = "32"
  }
  initialization {
    # uncomment and specify the datastore for cloud-init disk if default `local-lvm` is not available
    datastore_id      = "local-zfs"
    interface         = "ide0"
    user_data_file_id = proxmox_virtual_environment_file.ubuntu-cloud-init.id
    dns {
      servers = ["192.168.1.60", "2400:a842:c6d7:1:7492:f77f:c03b:b56f"]
    }

    ip_config {
      ipv4 {
        address = "dhcp"
      }
      ipv6 {
        address = "auto"
      }
    }

  }
  network_device {
    bridge = "vmbr0"
  }

  tpm_state {
    datastore_id = "local-zfs"
    version      = "v2.0"
  }

  serial_device {}
  provisioner "local-exec" {
    command = <<EOT
    ssh-keygen -R 192.168.1.122
    ssh-keyscan -H 192.168.1.122 >> ~/.ssh/known_hosts
    EOT
  }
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
