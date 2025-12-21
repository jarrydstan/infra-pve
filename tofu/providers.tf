terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}
variable "tailscale_auth_key" {}
variable "vm_hostname" {}
variable "vm_domain" {}
variable "pve_node" {}
variable "pve_user" {}
variable "pm_api_token" {}
variable "pve_password" {}
variable "ssh_public_key" {}
variable "ssh_private_key" {}
variable "ssh_keys" {}
variable "ci_user" {}

provider "proxmox" {
  endpoint  = "https://${var.pve_node}.${var.vm_domain}:8006/"
  api_token = var.pm_api_token
  ssh {
    agent    = true
    username = var.pve_user
  }
}
