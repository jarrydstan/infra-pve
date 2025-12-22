terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

provider "proxmox" {
  endpoint  = "https://${var.pve_node}.${var.vm_domain}:8006/"
  api_token = var.pm_api_token
  ssh {
    agent    = true
    username = var.pve_user
  }
}
