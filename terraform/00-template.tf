# Automated VM Template Creation
# This eliminates the manual script step - Terraform handles everything!

# Step 1: Download Ubuntu cloud image directly to Proxmox storage
resource "proxmox_virtual_environment_download_file" "ubuntu_cloud_image" {
  content_type = "iso"
  datastore_id = "local"
  node_name    = var.proxmox_node
  url          = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"

  # Optional: verify checksum
  checksum           = var.ubuntu_cloud_image_checksum != "" ? var.ubuntu_cloud_image_checksum : null
  checksum_algorithm = var.ubuntu_cloud_image_checksum != "" ? "sha256" : null

  overwrite = false
}

# Step 2: Create VM template from the downloaded image
resource "proxmox_virtual_environment_vm" "ubuntu_template" {
  name        = "ubuntu-cloud-template"
  description = "Ubuntu 22.04 Cloud-Init Template (managed by Terraform)"
  node_name   = var.proxmox_node
  vm_id       = var.vm_template_id

  # Mark as template
  template = true

  # Agent
  agent {
    enabled = true
  }

  # CPU configuration
  cpu {
    cores = 2
    type  = "host"
  }

  # Memory
  memory {
    dedicated = 3072
  }

  # Disk - use the downloaded cloud image
  disk {
    datastore_id = "local-lvm"
    file_id      = proxmox_virtual_environment_download_file.ubuntu_cloud_image.id
    file_format  = "raw"
    interface    = "virtio0"
    size         = 20
  }



  # Network
  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # Serial console
  serial_device {}

  # VGA settings
  vga {
    type = "serial0"
  }

  # Cloud-init configuration (will be inherited by clones)
  initialization {
    datastore_id = "local-lvm"
    interface    = "ide2"

    user_account {
      username = "ubuntu"
      keys     = [var.ssh_public_key]
    }

    vendor_data_file_id = proxmox_virtual_environment_file.vendor_data_cloud_config.id

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    dns {
      servers = ["8.8.8.8", "8.8.4.4"]
    }
  }

  lifecycle {
    ignore_changes = [
      # Template shouldn't change after creation
    ]
  }
}

output "template_id" {
  value       = proxmox_virtual_environment_vm.ubuntu_template.vm_id
  description = "VM template ID"
}

output "template_name" {
  value       = proxmox_virtual_environment_vm.ubuntu_template.name
  description = "VM template name"
}
