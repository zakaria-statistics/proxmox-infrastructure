# Proxmox IaC - VM Provisioning Practice

## What's Here

**Terraform** (VM provisioning):
- `00-template.tf` - Creates Ubuntu cloud-init template
- `test-vm.tf` - Simple test VM
- `terraform.tfvars` - Your Proxmox credentials (ready!)

**Ansible** (Basic config):
- `00-test-connectivity.yml` - Test SSH
- `01-vm-base.yml` - OS baseline setup

## Practice: Create a Simple VM

```bash
cd /root/claude/proxmox/terraform

# Initialize
terraform init

# Create template + test VM
terraform apply

# This creates:
# - Template VMID 9000
# - Test VM VMID 9001
# Does NOT touch your existing VMs (201-203)
```

## Safety First: Production Isolation

The Terraform and Ansible configurations in this directory are configured to use a **safe practice range** to avoid any interference with the existing Kubernetes cluster:

- **Production Cluster (DO NOT TOUCH via IaC):**
  - VMID 201: `k8s-control` (192.168.1.201)
  - VMID 202: `k8s-worker-01` (192.168.1.202)
  - VMID 203: `k8s-worker-02` (192.168.1.203)

- **Practice Environment (SAFE for IaC):**
  - VMID Range: `9000+`
  - IP Range: `192.168.1.221 - 192.168.1.223`
  - Name Suffix: `-practice` (e.g., `k8s-control-practice`)

## Focus Areas to Practice

1. **VM provisioning** - Create/destroy VMs
2. **Networking** - Static IPs, DHCP
3. **Storage** - Disks, datastores
4. **Cloud-init** - SSH keys, user setup
5. **RBAC** - Proxmox API tokens, permissions

Once comfortable, add more complex scenarios.
