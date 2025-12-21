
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
resource "proxmox_virtual_environment_vm" "homelab" {
  name            = "homelab"
  node_name       = "pve0"
  tags            = ["ansible", "debian", "docker", "opentofu"]
  vm_id           = 101
  keyboard_layout = "en-us"

  on_boot = true
  started = true

  machine = "q35"
  bios    = "ovmf"

  operating_system {
    type = "l26"
  }

  cpu {
    type    = "host"
    units   = 1024
    sockets = 1
    cores   = 10
    numa    = false
  }

  memory {
    dedicated = 32768
  }

  agent {
    enabled = true
    timeout = "15m"
    trim    = false
    type    = "virtio"
    wait_for_ip {
      ipv4 = true
      ipv6 = true
    }
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  disk {
    interface    = "scsi0"
    datastore_id = "DEV"
    size         = 202
    file_format  = "raw"

    cache    = "none"
    aio      = "io_uring"
    iothread = true

    backup    = true
    replicate = true
  }

  disk {
    interface    = "scsi1"
    datastore_id = "DATA"
    size         = 2012
    file_format  = "raw"

    cache    = "none"
    aio      = "io_uring"
    iothread = true

    backup    = true
    replicate = true
  }

  efi_disk {
    datastore_id      = "DEV"
    file_format       = "raw"
    type              = "4m"
    pre_enrolled_keys = true
  }

  tpm_state {
    datastore_id = "DEV"
    version      = "v2.0"
  }

  scsi_hardware = "virtio-scsi-single"

  vga {
    type   = "virtio"
    memory = 16
  }

  startup {
    order = 1
  }
  lifecycle {
    prevent_destroy = true
  }

  protection                           = true
  delete_unreferenced_disks_on_destroy = false
  purge_on_destroy                     = false
  reboot_after_update                  = false
}
resource "proxmox_virtual_environment_vm" "media" {
  name            = "media"
  node_name       = "pve0"
  tags            = ["ansible", "debian", "docker", "opentofu"]
  vm_id           = 105
  keyboard_layout = "en-us"

  on_boot = true
  started = true

  machine = "q35"
  bios    = "ovmf"

  operating_system {
    type = "l26"
  }

  cpu {
    type    = "host"
    units   = 1024
    sockets = 2
    cores   = 10
    numa    = false
  }

  memory {
    dedicated = 49152
  }

  agent {
    enabled = true
    timeout = "15m"
    trim    = false
    type    = "virtio"
    wait_for_ip {
      ipv4 = true
      ipv6 = true
    }
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = true
  }
  hostpci {
    device = "hostpci0"
    id     = "0000:5e:00"
    pcie   = true
    xvga   = true
    rombar = true
  }
  disk {
    interface    = "scsi0"
    datastore_id = "DEV"
    size         = 282
    file_format  = "raw"
    ssd          = true
    cache        = "none"
    aio          = "io_uring"
    iothread     = true

    backup    = true
    replicate = true
  }

  disk {
    interface    = "scsi1"
    datastore_id = "DATA"
    size         = 850
    file_format  = "raw"

    cache    = "none"
    aio      = "io_uring"
    iothread = true

    backup    = true
    replicate = true
  }
  disk {
    interface    = "scsi2"
    datastore_id = "DEV"
    size         = 32
    file_format  = "raw"

    cache     = "none"
    aio       = "io_uring"
    iothread  = true
    ssd       = true
    backup    = true
    replicate = true
  }

  efi_disk {
    datastore_id      = "DEV"
    file_format       = "raw"
    type              = "4m"
    pre_enrolled_keys = true
  }

  tpm_state {
    datastore_id = "DEV"
    version      = "v2.0"
  }

  scsi_hardware = "virtio-scsi-single"
  serial_device {
    device = "socket"
  }

  startup {
    order    = 3
    up_delay = 10
  }
  lifecycle {
    prevent_destroy = true
  }

  protection                           = true
  delete_unreferenced_disks_on_destroy = false
  purge_on_destroy                     = false
  reboot_after_update                  = false
}
resource "proxmox_virtual_environment_vm" "sso" {
  name            = "sso"
  node_name       = "pve0"
  tags            = ["ansible", "debian", "docker", "opentofu"]
  vm_id           = 106
  keyboard_layout = "en-us"

  on_boot = true
  started = true

  # machine = "pc"
  bios = "ovmf"

  operating_system {
    type = "l26"
  }

  cpu {
    type    = "host"
    units   = 1024
    sockets = 2
    cores   = 4
    numa    = false
  }

  memory {
    dedicated = 24576
    floating  = 2048
  }

  agent {
    enabled = true
    timeout = "15m"
    trim    = false
    type    = "virtio"
    wait_for_ip {
      ipv4 = true
      ipv6 = true
    }
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = true
  }

  disk {
    interface    = "scsi0"
    datastore_id = "DEV"
    size         = 182
    file_format  = "raw"
    ssd          = true

    cache    = "none"
    aio      = "io_uring"
    iothread = false

    backup    = true
    replicate = true
  }

  efi_disk {
    datastore_id      = "DEV"
    file_format       = "raw"
    type              = "4m"
    pre_enrolled_keys = true
  }

  tpm_state {
    datastore_id = "DEV"
    version      = "v2.0"
  }

  scsi_hardware = "virtio-scsi-pci"

  vga {
    type   = "virtio"
    memory = 16
  }

  startup {
    order    = 2
    up_delay = 10
  }
  lifecycle {
    prevent_destroy = true
  }

  protection                           = true
  delete_unreferenced_disks_on_destroy = false
  purge_on_destroy                     = false
  reboot_after_update                  = false
}
# resource "random_password" "ubuntu_vm_password" {
#   length           = 16
#   override_special = "_%@"
#   special          = true
# }

# output "ubuntu_vm_password" {
#   value     = random_password.ubuntu_vm_password.result
#   sensitive = true
# }
