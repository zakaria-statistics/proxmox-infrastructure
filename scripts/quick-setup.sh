#!/bin/bash
# Quick setup script for Proxmox IaC environment

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROXMOX_DIR="$(dirname "$SCRIPT_DIR")"

echo "========================================="
echo "Proxmox IaC Quick Setup"
echo "========================================="
echo ""

# Check if running in the right directory
if [ ! -f "$PROXMOX_DIR/README.md" ]; then
    echo "❌ Error: Run this from proxmox/scripts/ directory"
    exit 1
fi

# Check for required tools
echo "Checking required tools..."
MISSING_TOOLS=()

if ! command -v terraform &> /dev/null; then
    MISSING_TOOLS+=("terraform")
fi

if ! command -v ansible &> /dev/null; then
    MISSING_TOOLS+=("ansible")
fi

if [ ${#MISSING_TOOLS[@]} -gt 0 ]; then
    echo "⚠️  Missing tools: ${MISSING_TOOLS[*]}"
    echo ""
    echo "Install with:"
    echo "  cd /root/claude/cloud-infra"
    echo "  ./setup-tools.sh"
    exit 1
fi

echo "✅ Terraform: $(terraform version -json | jq -r .terraform_version)"
echo "✅ Ansible: $(ansible --version | head -n1)"
echo ""

# Set up terraform.tfvars if it doesn't exist
if [ ! -f "$PROXMOX_DIR/terraform/terraform.tfvars" ]; then
    echo "Setting up terraform.tfvars..."
    cp "$PROXMOX_DIR/terraform/terraform.tfvars.example" "$PROXMOX_DIR/terraform/terraform.tfvars"
    echo "⚠️  Created terraform.tfvars from example"
    echo "   Edit with your Proxmox details: $PROXMOX_DIR/terraform/terraform.tfvars"
    echo ""
fi

# Check if SSH key exists
if [ -f "$HOME/.ssh/id_rsa.pub" ]; then
    SSH_KEY=$(cat $HOME/.ssh/id_rsa.pub)
    echo "✅ Found SSH public key: $HOME/.ssh/id_rsa.pub"
    echo ""
    echo "Add this to terraform.tfvars:"
    echo "ssh_public_key = \"$SSH_KEY\""
    echo ""
elif [ -f "$HOME/.ssh/id_ed25519.pub" ]; then
    SSH_KEY=$(cat $HOME/.ssh/id_ed25519.pub)
    echo "✅ Found SSH public key: $HOME/.ssh/id_ed25519.pub"
    echo ""
    echo "Add this to terraform.tfvars:"
    echo "ssh_public_key = \"$SSH_KEY\""
    echo ""
else
    echo "⚠️  No SSH key found. Generate one:"
    echo "   ssh-keygen -t ed25519 -C 'proxmox-terraform'"
    echo ""
fi

echo "========================================="
echo "Next Steps"
echo "========================================="
echo ""
echo "1. Create VM template on Proxmox host:"
echo "   scp scripts/create-vm-template.sh root@<proxmox-ip>:/tmp/"
echo "   ssh root@<proxmox-ip> /tmp/create-vm-template.sh"
echo ""
echo "2. Configure Terraform:"
echo "   cd terraform"
echo "   nano terraform.tfvars  # Edit with your Proxmox details"
echo ""
echo "3. Initialize and test:"
echo "   terraform init"
echo "   terraform plan"
echo ""
echo "See PROXMOX-IAC-QUICKSTART.md for detailed guide"
echo "========================================="
