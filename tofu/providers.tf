terraform {
  required_providers {
    proxmox = {
      source  = "Telmate/proxmox"
      version = "3.0.2-rc06"
    }
    bpg = {
      source = "bpg/proxmox"
    }
  }
}
variable "pm_api_token_secret" {}
variable "pm_api_token_id" {}
variable "pm_api_url" {}
variable "tailscale_auth_key" {}
variable "pve_user" {}
variable "pve_password" {}
variable "pve_host" {}
variable "pve0_host" {}
variable "ssh_public_key" {}
variable "ssh_private_key" {}
variable "vm_hostname" {}
variable "vm_hostname0" {}
variable "vm_hostname1" {}
variable "vm_domain" {}
variable "ssh_keys" {}
variable "ci_user" {}

provider "proxmox" {
  pm_api_url          = var.pm_api_url
  pm_api_token_secret = var.pm_api_token_secret
  pm_api_token_id     = var.pm_api_token_id
}
provider bpg {
  endpoint = var.pm_api_url
  api_token = join("=",[var.pm_api_token_id,var.pm_api_token_secret])
}