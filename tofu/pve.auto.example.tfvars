tailscale_auth_key = string
pm_api_token       = string
pm_endpoint        = string
pve_host           = string
pve_user           = string
pve_password       = string
vm_hostname        = string
vm_domain          = string
ssh_public_key     = string
ssh_private_key    = string
ssh_keys           = string
ci_user            = string
vm_base = {
  machine = string
  bios    = string
  operating_system = {
    type = string
  }
  agent = {
    enabled = bool
  }
  startup = {
    order      = string
    up_delay   = string
    down_delay = string
  }
  cpu = {
    cores = 2
    type  = string
  }
  memory = {
    dedicated = number
  }
  disk = {
    datastore_id = string
    interface    = string
    ssd          = bool
    size         = number
  }
  tpm_state = {
    datastore_id = string
    version      = string
  }
  network_device = {
    bridge = string
  }
  initialization = {
    datastore_id = string
    interface    = string
    dns = {
      servers = [string]
    }

    ip_config = {
      ipv4 = {
        address = string
      }
      ipv6 = {
        address = string
      }
    }
  }
}
vms = {
  gitlab-runner-1 = {
    vm_id = 0
    name  = string
  }
}
