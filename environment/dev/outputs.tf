# ──────────────────────────────────────────────────────────
# 📤 Output: Resource Group IDs
# 🎯 Returns a map of all created Azure Resource Group IDs.
#    Key = RG name, Value = RG Resource ID.
# ──────────────────────────────────────────────────────────
output "resource_group_ids" {
  description = "IDs of created resource groups in the dev environment."
  value       = { for k, m in module.resource_groups : k => m.id }
}

# ──────────────────────────────────────────────────────────
# 📤 Output: Virtual Network IDs
# 🎯 Returns a map of all created Azure VNet IDs.
#    Key = VNet name, Value = VNet Resource ID.
# ──────────────────────────────────────────────────────────
output "virtual_network_ids" {
  description = "IDs of created virtual networks in the dev environment."
  value       = { for k, m in module.virtual_networks : k => m.virtual_network_id }
}

# ──────────────────────────────────────────────────────────
# 📤 Output: Subnet IDs
# 🎯 Returns a nested map of all created subnet IDs.
#    Key = VNet name → Value = map of subnet_name → subnet_id
# ──────────────────────────────────────────────────────────
output "subnet_ids" {
  description = "IDs of created subnets in the dev environment."
  value       = { for k, m in module.virtual_networks : k => m.subnet_ids }
}

# ──────────────────────────────────────────────────────────
# 📤 Output: Compute VM IDs
# 🎯 Returns a map of all created Azure VM IDs.
#    Key = compute group name → Value = map of VM names → VM IDs
# ──────────────────────────────────────────────────────────
output "compute_vm_ids" {
  description = "IDs of created compute VMs in the dev environment."
  value       = { for k, m in module.compute : k => m.vm_ids }
}
