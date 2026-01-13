variable "proxmox_host" {
  description = "Proxmox API endpoint (e.g., https://192.168.1.50:8006)"
  type        = string
  default     = "https://localhost:8006"
}

variable "proxmox_token_id" {
  description = "Proxmox API token ID (e.g., terraform@pve!mcp-token)"
  type        = string
}

variable "proxmox_token_secret" {
  description = "Proxmox API token secret"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Proxmox node name"
  type        = string
  default     = "pve"
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
}

variable "vm_template_id" {
  description = "Template VMID to clone from"
  type        = number
  default     = 9000
}

variable "proxmox_ssh_private_key_path" {
  description = "Path to the SSH private key used to connect to the Proxmox host"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "ubuntu_cloud_image_checksum" {
  description = "SHA256 checksum of Ubuntu cloud image (optional, leave empty to skip verification)"
  type        = string
  default     = ""
}

# Network Configuration
variable "network_gateway" {
  description = "Network gateway IP"
  type        = string
  default     = "192.168.11.1"
}

variable "k8s_control_ip" {
  description = "K8s control plane IP (CIDR notation, e.g., 192.168.11.221/24)"
  type        = string
  default     = "192.168.11.221/24"
}

variable "k8s_worker_01_ip" {
  description = "K8s worker 01 IP (CIDR notation)"
  type        = string
  default     = "192.168.11.222/24"
}

variable "k8s_worker_02_ip" {
  description = "K8s worker 02 IP (CIDR notation)"
  type        = string
  default     = "192.168.11.223/24"
}
