# ═══════════════════════════════════════════════════════════
# 🏭 ENVIRONMENT: Production (Prod)
# 📂 Terraform Outputs (outputs.tf)
# 🎯 Exports key identifiers from the Prod infrastructure.
#    Useful for cross-referencing resources across modules
#    and for CI/CD pipeline integration.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📦 Output: Resource Group IDs
# 🎯 Maps each RG key to its Azure Resource Manager ID.
# 📌 Example: rg-landing-zone-prod → /subscriptions/xxx/resourceGroups/rg-landing-zone-prod
# ──────────────────────────────────────────────────────────
output "resource_group_ids" {
  description = "IDs of created resource groups in the prod environment."
  value       = { for k, m in module.resource_groups : k => m.id }
}

# ──────────────────────────────────────────────────────────
# 🌐 Output: Virtual Network IDs
# 🎯 Maps each VNet key to its Azure Virtual Network ID.
# 📌 Example: prod_vnet → /subscriptions/xxx/resourceGroups/.../providers/Microsoft.Network/virtualNetworks/vnet-landing-zone-prod
# ──────────────────────────────────────────────────────────
output "virtual_network_ids" {
  description = "IDs of created virtual networks in the prod environment."
  value       = { for k, m in module.virtual_networks : k => m.virtual_network_id }
}

# ──────────────────────────────────────────────────────────
# 🌐 Output: Subnet IDs
# 🎯 Maps each VNet key to a map of subnet names → subnet IDs.
# 📌 Example: prod_vnet → { snet-app → /subscriptions/.../subnets/snet-app, snet-db → ... }
# ──────────────────────────────────────────────────────────
output "subnet_ids" {
  description = "IDs of created subnets in the prod environment."
  value       = { for k, m in module.virtual_networks : k => m.subnet_ids }
}

# ──────────────────────────────────────────────────────────
# 💻 Output: Compute VM IDs
# 🎯 Maps each compute group key to a list of VM resource IDs.
# 📌 Example: prod_compute → [/subscriptions/.../vm-dev-01]
# ──────────────────────────────────────────────────────────
output "compute_vm_ids" {
  description = "IDs of created compute VMs in the prod environment."
  value       = { for k, m in module.compute : k => m.vm_ids }
}
