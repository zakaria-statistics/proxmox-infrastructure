provider "proxmox" {
  endpoint  = var.proxmox_host
  api_token = "${var.proxmox_token_id}=${var.proxmox_token_secret}"
  insecure  = true # Set to false in production with valid certs

  ssh {
    agent       = true
    username    = "root"
    private_key = file(var.proxmox_ssh_private_key_path)
  }
}
