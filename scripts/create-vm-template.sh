#!/bin/bash
# Creates Ubuntu cloud-init template in Proxmox
# Run this script ON the Proxmox host

set -e

TEMPLATE_ID=9000
TEMPLATE_NAME="ubuntu-cloud-template"
STORAGE="local-lvm"  # Change to your storage pool name
UBUNTU_VERSION="jammy"  # Ubuntu 22.04

echo "========================================="
echo "Proxmox VM Template Creation"
echo "========================================="
echo "Template ID: $TEMPLATE_ID"
echo "Template Name: $TEMPLATE_NAME"
echo "Storage: $STORAGE"
echo "Ubuntu: $UBUNTU_VERSION"
echo "========================================="

# Check if template already exists
if qm status $TEMPLATE_ID &>/dev/null; then
    echo "⚠️  VM/Template with ID $TEMPLATE_ID already exists!"
    read -p "Destroy and recreate? (yes/no): " confirm
    if [ "$confirm" == "yes" ]; then
        qm destroy $TEMPLATE_ID
        echo "✅ Destroyed existing VM $TEMPLATE_ID"
    else
        echo "❌ Aborted"
        exit 1
    fi
fi

echo ""
echo "Step 1: Downloading Ubuntu cloud image..."
cd /tmp
if [ ! -f "${UBUNTU_VERSION}-server-cloudimg-amd64.img" ]; then
    wget -q --show-progress \
        https://cloud-images.ubuntu.com/${UBUNTU_VERSION}/current/${UBUNTU_VERSION}-server-cloudimg-amd64.img
    echo "✅ Downloaded Ubuntu cloud image"
else
    echo "✅ Image already exists, skipping download"
fi

echo ""
echo "Step 2: Creating VM..."
qm create $TEMPLATE_ID \
    --name $TEMPLATE_NAME \
    --memory 2048 \
    --cores 2 \
    --net0 virtio,bridge=vmbr0
echo "✅ VM created"

echo ""
echo "Step 3: Importing disk..."
qm importdisk $TEMPLATE_ID ${UBUNTU_VERSION}-server-cloudimg-amd64.img $STORAGE
echo "✅ Disk imported"

echo ""
echo "Step 4: Configuring VM..."
qm set $TEMPLATE_ID --scsihw virtio-scsi-pci --scsi0 $STORAGE:vm-$TEMPLATE_ID-disk-0
qm set $TEMPLATE_ID --ide2 $STORAGE:cloudinit
qm set $TEMPLATE_ID --boot c --bootdisk scsi0
qm set $TEMPLATE_ID --serial0 socket --vga serial0
qm set $TEMPLATE_ID --agent enabled=1
qm set $TEMPLATE_ID --description "Ubuntu $UBUNTU_VERSION Cloud-Init Template"
echo "✅ VM configured"

echo ""
echo "Step 5: Converting to template..."
qm template $TEMPLATE_ID
echo "✅ Template created"

echo ""
echo "========================================="
echo "✅ SUCCESS: Template created!"
echo "========================================="
echo "Template ID: $TEMPLATE_ID"
echo "Template Name: $TEMPLATE_NAME"
echo ""
echo "Verify in Proxmox UI or run:"
echo "  qm list | grep $TEMPLATE_ID"
echo ""
echo "Next steps:"
echo "  1. Configure terraform.tfvars with Proxmox details"
echo "  2. Run: cd /root/claude/proxmox/terraform && terraform init"
echo "  3. Run: terraform plan"
echo "========================================="
