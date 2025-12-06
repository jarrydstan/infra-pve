
# Create a local copy of the file, to transfer to Proxmox
resource "local_file" "ubuntu-cloud-init-cfg" {
  content = templatefile("${path.module}/cloud-init/pve0.tftpl", {
    ssh_key            = file("~/.ssh/id_ed25519.pub"),
    hostname           = var.vm_hostname0,
    domain             = var.vm_domain,
    tailscale_auth_key = var.tailscale_auth_key,
    password           = random_password.ubuntu_vm_password.bcrypt_hash,
    hostname           = proxmox_virtual_environment_vm.gitlab-runner.name
  })
  filename = "${path.module}/files/ubuntu-cloud-init.cfg"
}
resource "proxmox_virtual_environment_file" "ubuntu-cloud-init" {
  depends_on   = [local_file.ubuntu-cloud-init-cfg]
  node_name    = var.pve_node
  content_type = "snippets"
  datastore_id = "local"
  source_file {
    path      = local_file.ubuntu-cloud.filename
    file_name = "/var/lib/vz/snippets/ubuntu-cloud-init.yml"
  }
}
resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  content_type = "import"
  datastore_id = var.pve_node
  url          = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name    = "noble-server-cloudimg-amd64.raw"
}
resource "proxmox_virtual_environment_vm" "gitlab-runner" {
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
    iothread     = true
    ssd          = true
    size         = "32"
  }
  initialization {
    # uncomment and specify the datastore for cloud-init disk if default `local-lvm` is not available
    datastore_id = "local-zfs"
    interface    = "ide0"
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

    user_account {
      keys     = [trimspace(tls_private_key.ubuntu_vm_key.public_key_openssh)]
      password = random_password.ubuntu_vm_password.result
      username = "ubuntu"
    }

    user_data_file_id = proxmox_virtual_environment_file.cloud_config.id
  }
  network_device {
    bridge = "vmbr0"
  }

  operating_system {
    type = "l26"
  }

  tpm_state {
    datastore_id = "local-zfs"
    version      = "v2.0"
  }

  serial_device {}

  virtiofs {
    mapping   = "data_share"
    cache     = "always"
    direct_io = true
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
resource "proxmox_vm_qemu" "ubuntu-cloud" {
  depends_on = [
    null_resource.ubuntu-cloud
  ]
  count            = 1
  vmid             = 1001
  name             = "ubuntu"
  desc             = "ubuntu cloud image"
  target_node      = "pve0"
  agent            = 1
  clone            = "ubuntu-cloud0"
  cores            = 1
  cpu_type         = "host"
  memory           = 1024
  scsihw           = "virtio-scsi-single"
  boot             = "order=scsi0"
  hotplug          = "network"
  vm_state         = "running"
  automatic_reboot = true
  cicustom         = "vendor=local:snippets/ubuntu-cloud-init.yml"
  ciupgrade        = true
  ipconfig0        = "ip=192.168.1.11/24,gw=192.168.1.1,ip6=auto"
  ciuser           = var.ci_user
  sshkeys          = var.ssh_keys
  serial {
    id = 0
  }
  vga {
    type = "virtio"
  }
  pcis {
    pci0 {
      mapping {
        mapping_id    = "nvidia"
        pcie          = true
        primary_gpu   = false
        rombar        = true
        device_id     = "2503"
        vendor_id     = "10de"
        sub_device_id = "1377"
        sub_vendor_id = "196e"
      }
    }
  }
  efidisk {
    efitype = "4m"
    storage = "local-zfs"
  }
  disks {
    ide {
      ide2 {
        cloudinit {
          storage = "local-zfs"
        }
      }
    }
    scsi {
      scsi0 {
        disk {
          storage    = "local-zfs"
          size       = "50G"
          emulatessd = true
          iothread   = true
        }
      }
    }
  }
  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }
  provisioner "local-exec" {
    command = <<EOT
    ssh-keygen -R 192.168.1.11
    ssh-keyscan -H 192.168.1.11 >> ~/.ssh/known_hosts
  EOT
  }

}


# import {
#   to = proxmox_vm_qemu.test
#   id = "pve0/qemu/1002"
# }
# # Create a local copy of the file, to transfer to Proxmox
# resource "local_file" "debian-cloudinit" {
#   # content   = data.template_file.debian-cloudinit.rendered
#   content  = templatefile("${path.module}/cloud-init/pve0.tftpl", { ssh_key = file("~/.ssh/id_ed25519.pub"), hostname = var.vm_hostname1, domain = var.vm_domain, tailscale_auth_key = var.tailscale_auth_key })
#   filename = "${path.module}/files/debian-cloudinit.cfg"
# }

