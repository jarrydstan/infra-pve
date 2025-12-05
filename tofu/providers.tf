terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}
variable "pm_api_token" {}
variable "pm_endpoint" {}
variable "tailscale_auth_key" {}
variable "pve_user" {}
variable "pve_password" {}
variable "pve_host" {}
variable "ssh_public_key" {}
variable "ssh_private_key" {}
variable "vm_hostname" {}
variable "vm_hostname0" {}
variable "vm_hostname1" {}
variable "vm_domain" {}
variable "ssh_keys" {}
variable "ci_user" {}

provider "proxmox" {
  endpoint = var.pm_api_url
  api_token = var.pm_api_token
}