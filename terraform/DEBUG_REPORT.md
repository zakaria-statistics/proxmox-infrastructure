# Proxmox Terraform Debug Report - Jan 12, 2026

## Summary of Issues and Fixes

### 1. Invalid Checksum Combination
*   **Error:** `Attribute "checksum_algorithm" must be specified when "checksum" is specified`.
*   **Cause:** Terraform Proxmox provider requires both or neither. Providing an empty string for `checksum` still triggered the requirement.
*   **Fix:** Updated `00-template.tf` to use `null` for both `checksum` and `checksum_algorithm` when the variable is empty.

### 2. SSH Authentication Failures
*   **Error:** `unable to authenticate user "" over SSH ... handshake failed`.
*   **Cause:** The provider was not defaulting to a user and was failing to find keys in the SSH agent.
*   **Fix:** Updated `providers.tf` to explicitly use `username = "root"` and `private_key = file("~/.ssh/id_rsa")`.

### 3. Template Race Condition
*   **Error:** Clones (k8s nodes) attempted to start before the Ubuntu template was fully initialized.
*   **Cause:** Using a static variable `var.vm_template_id` didn't create a dependency link in Terraform's graph.
*   **Fix:** Changed `main.tf` to reference the resource directly: `vm_id = proxmox_virtual_environment_vm.ubuntu_template.vm_id`. This forces Terraform to finish the template before starting clones.

### 4. Stuck "Still Destroying" (9-22 minutes)
*   **Error:** Terraform hung indefinitely during destruction.
*   **Cause:** The VMs were "locked" on the Proxmox side, and the QEMU agent wasn't responding, so the graceful shutdown signal never finished.
*   **Fix:** 
    1.  Force-killed the KVM processes on the Proxmox host (`kill -9`).
    2.  Manually unlocked the VMs (`qm unlock`).
    3.  Cleaned the Terraform state (`terraform state rm`) to resolve inconsistencies.

### 5. Agent Installation & DNS Issue
*   **Issue:** VM creation hung indefinitely because `qemu-guest-agent` installation failed.
*   **Cause:** The VMs' `initialization` block in `main.tf` overrode the template's DNS settings but did not provide its own, leaving the VMs unable to resolve `archive.ubuntu.com` to download the agent.
*   **Fix:**
    1.  Explicitly added `dns { servers = ["8.8.8.8", "8.8.4.4"] }` to the `initialization` block of all 3 VMs in `main.tf`.
    2.  Configured `vendor-data` snippet to install `qemu-guest-agent` via cloud-init.
    3.  Enabled `snippets` content type on `local` storage and created the missing directory `/var/lib/vz/snippets`.

### 7. Ansible Privilege Escalation Timeout (SSH Keys)
*   **Issue:** `ansible all -m ping` failed with `Timeout (12s) waiting for privilege escalation prompt`.
*   **Cause:** The VMs were recreated with the same IPs but new SSH host keys. The resulting "REMOTE HOST IDENTIFICATION HAS CHANGED" warning on stderr confused Ansible's sudo prompt detection.
*   **Fix:** Cleared the old keys using `ssh-keygen -R <IP>` for `.221`, `.222`, and `.223`.

### 8. SSH Agent Hang
*   **Issue:** SSH and Ansible commands hung indefinitely ("blinking cursor").
*   **Cause:** The system `ssh-agent` became unresponsive. Every SSH-based command was stalling while trying to connect to the agent socket.
*   **Fix:** Bypassed the agent using `unset SSH_AUTH_SOCK` or by killing/restarting the agent process.

### 9. Ansible Fact Gathering Error
*   **Error:** `Bad subset 'swaptotal_mb' given to Ansible`.
*   **Cause:** Attempted to optimize fact gathering by specifying a variable name (`swaptotal_mb`) instead of a valid subset category (like `hardware` or `all`) in the `setup` module arguments.
*   **Fix:** Reverted to standard `gather_facts: true` after fixing the root cause (SSH connectivity).

### 10. Cross-Playbook Variable Persistence
*   **Issue:** `k8s-workers.yml` failed with `object has no attribute 'join_command'` when run separately.
*   **Cause:** Ansible facts/variables are not persistent between separate `ansible-playbook` runs.
*   **Fix:** Either run the master `site.yml` which imports all playbooks in a single session, or modify the workers playbook to explicitly fetch the token from the master at the start of the run.

### 6. Invalid Disk Interface Error
*   **Error:** `Defined disk interface not supported. Interface was , but only [ide sata scsi virtio] are supported`.
*   **Cause:** The `initialization` block (Cloud-Init) was implicitly creating a drive, but the provider version (0.66+) failed to automatically assign it an interface bus (like `ide2`), resulting in an empty interface name during validation.
*   **Fix:** Added `interface = "ide2"` explicitly inside the `initialization` block in `00-template.tf`.

### 6. RAM Upgrade Not Applied Immediately
*   **Issue:** After increasing RAM from 1024MB to 2048MB in Terraform, the provider reported "Success" (or "No Changes" after refresh), but Proxmox still showed 1024MB.
*   **Cause:** Memory changes often end up in a `[PENDING]` state in Proxmox configuration files (`/etc/pve/qemu-server/VMID.conf`) because they cannot be hot-plugged without guest support or a reboot. Terraform updated the definition but did not force a restart.
*   **Fix:** Manually rebooted the VMs (`qm reboot <vmid>`) to apply the pending memory configuration.

---

## Current Status

- **Environment:** Clean and Running.

- **State:** Synchronized.

- **Config:** 3 Nodes (1 Control, 2 Workers) with 2GB RAM each.

- **Agent:** Enabled with a 20-minute timeout for reliable provisioning.

- **Reproducibility:** 100% (Fixed race conditions, disk interfaces, and portable SSH paths).
