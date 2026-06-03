# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Compute (03_compute)
# 📂 Output Definitions (outputs.tf)
# 🎯 Exports ALL values downstream environments need to reference
#    this compute module (VM IDs, NIC IDs).
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🖥️ Virtual Machine IDs Map
# 🎯 Map of VM ARM resource IDs keyed by VM instance name
# 📌 Format: { "vm1": "/subscriptions/.../resourceGroups/.../providers/Microsoft.Compute/virtualMachines/vm1" }
# 📌 Key is the VM name, Value is the full ARM resource ID
# ──────────────────────────────────────────────────────────
output "vm_ids" {
  description = "Map of Azure VM resource IDs created."
  value       = { for k, v in azurerm_linux_virtual_machine.vm : k => v.id }
}

# ──────────────────────────────────────────────────────────
# 🌐 Network Interface (NIC) IDs Map
# 🎯 Map of NIC ARM resource IDs keyed by NIC name
# 📌 Format: { "vm1": "/subscriptions/.../networkInterfaces/nic-vm1" }
# 📌 Key is the VM name (maps to the NIC name "nic-{vm-name}"), Value is the full ARM resource ID
# ──────────────────────────────────────────────────────────
output "nic_ids" {
  description = "Map of Azure NIC resource IDs created."
  value       = { for k, v in azurerm_network_interface.vm : k => v.id }
}

# ──────────────────────────────────────────────────────────
# 🌍 Public IP Addresses Map
# 🎯 Map of public IP addresses keyed by VM name
# 📌 Only includes VMs with enable_public_ip = true
# 📌 Format: { "vm1": "20.45.67.89" }
# 📌 Returns empty map {} if no VMs have public IPs
# ──────────────────────────────────────────────────────────
output "public_ip_addresses" {
  description = "Map of public IP addresses for VMs."
  value       = { for k, pip in azurerm_public_ip.vm : k => pip.ip_address }
}

# ──────────────────────────────────────────────────────────
# 🔒 Private IP Addresses Map
# 🎯 Map of private/internal IP addresses keyed by VM name
# 📌 Includes ALL VMs regardless of public IP status
# 📌 Format: { "vm1": "10.0.1.4", "vm2": "10.0.1.5" }
# 📌 Used for internal service discovery and VM-to-VM communication
# ──────────────────────────────────────────────────────────
output "private_ip_addresses" {
  description = "Map of private IP addresses for VMs."
  value       = { for k, nic in azurerm_network_interface.vm : k => nic.private_ip_address }
}
