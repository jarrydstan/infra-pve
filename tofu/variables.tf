variable "tailscale_auth_key" {
  type = string
}
variable "vm_hostname" {
  type = string
}
variable "vm_domain" {
  type = string
}
variable "pve_node" {
  type = string
}
variable "pve_user" {
  type = string
}
variable "pm_api_token" {
  type      = string
  sensitive = true
}
variable "pve_password" {
  type      = string
  sensitive = true
}
variable "ssh_public_key" {}
variable "ssh_private_key" {}
variable "ssh_keys" {}
variable "ci_user" {}
variable "vm_base" {
  description = "Base Proxmox VM configuration"
  type = object({
    machine = string
    bios    = string
    operating_system = object({
      type = string
    })
    agent = object({
      enabled = bool
    })
    startup = object({
      order      = string
      up_delay   = string
      down_delay = string
    })

    cpu = object({
      cores = number
      type  = string
    })

    memory = object({
      dedicated = number
    })

    disk = object({
      datastore_id = string
      interface    = string
      ssd          = bool
      size         = number
      backup       = bool
      replicate    = bool
    })

    tpm_state = object({
      datastore_id = string
      version      = string
    })
    network_device = object({
      bridge = string
    })
    initialization = object({
      datastore_id = string
      interface    = string
      # user_data_file_id = string ## Created in resource
      dns = object({
        servers = list(string)
      })

      ip_config = object({
        ipv4 = object({
          address = string
        })
        ipv6 = object({
          address = string
        })
      })

    })
  })
}
variable "vms" {
  type = map(object({
    vm_id = number
    name  = string

    # optional overrides
    cpu    = optional(object({ cores = number }))
    memory = optional(object({ dedicated = number }))
    disk   = optional(object({ size = number }))

  }))
}


