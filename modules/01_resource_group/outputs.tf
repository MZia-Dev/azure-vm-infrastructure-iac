# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Resource Group (01_resource_group)
# 📂 Output Definitions (outputs.tf)
# 🎯 Exports ALL values downstream environments need to reference
#    this resource group (IDs, names, locations for chaining).
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🆔 Resource Group ARM Resource ID
# 🎯 The full Azure Resource Manager ID path.
# 📌 Used by other modules to reference this RG in dependencies.
# 📌 Format: /subscriptions/{sub-id}/resourceGroups/{rg-name}
# ──────────────────────────────────────────────────────────
output "id" {
  description = "The ID of the created resource group."
  value       = azurerm_resource_group.landing_zone.id
}

# ──────────────────────────────────────────────────────────
# 📛 Resource Group Name
# 🎯 The display name of the created Resource Group.
# 📌 Used by networking/compute modules for resource grouping.
# ──────────────────────────────────────────────────────────
output "name" {
  description = "Name of the created resource group."
  value       = azurerm_resource_group.landing_zone.name
}

# ──────────────────────────────────────────────────────────
# 🌍 Resource Group Location / Region
# 🎯 The Azure geographic region where this RG resides.
# 📌 Used to ensure resources are deployed in the same region.
# ──────────────────────────────────────────────────────────
output "location" {
  description = "Azure location of the created resource group."
  value       = azurerm_resource_group.landing_zone.location
}
