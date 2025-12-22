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
