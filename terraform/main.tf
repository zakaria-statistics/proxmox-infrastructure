# Main Terraform Configuration for K8s Practice Cluster
# Deploys 3 VMs: 1 Control Plane, 2 Workers
# Safe Range: IDs 9010-9012, IPs .221-.223

resource "proxmox_virtual_environment_vm" "k8s_control" {
  name      = "k8s-control-practice"
  node_name = var.proxmox_node
  vm_id     = 9010

  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
  }

  agent {
    enabled = true
    timeout = "20m"
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 3072
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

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
        address = var.k8s_control_ip
        gateway = var.network_gateway
      }
    }

    dns {
      servers = ["8.8.8.8", "8.8.4.4"]
    }
  }

  lifecycle {
    ignore_changes = [
    ]
  }
}

resource "proxmox_virtual_environment_vm" "k8s_worker_01" {
  name      = "k8s-worker-01-practice"
  node_name = var.proxmox_node
  vm_id     = 9011

  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
  }

  agent {
    enabled = true
    timeout = "20m"
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 3072
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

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
        address = var.k8s_worker_01_ip
        gateway = var.network_gateway
      }
    }

    dns {
      servers = ["8.8.8.8", "8.8.4.4"]
    }
  }

  lifecycle {
    ignore_changes = [
    ]
  }
}

resource "proxmox_virtual_environment_vm" "k8s_worker_02" {
  name      = "k8s-worker-02-practice"
  node_name = var.proxmox_node
  vm_id     = 9012

  clone {
    vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id
  }

  agent {
    enabled = true
    timeout = "20m"
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 3072
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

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
        address = var.k8s_worker_02_ip
        gateway = var.network_gateway
      }
    }

    dns {
      servers = ["8.8.8.8", "8.8.4.4"]
    }
  }

  lifecycle {
    ignore_changes = [
    ]
  }
}

# Generate Ansible Inventory
resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/ansible-inventory.tpl", {
    control_ip   = var.k8s_control_ip
    worker_01_ip = var.k8s_worker_01_ip
    worker_02_ip = var.k8s_worker_02_ip
  })
  filename = "${path.module}/../ansible/inventory/hosts.ini"
  file_permission = "0644"
}
