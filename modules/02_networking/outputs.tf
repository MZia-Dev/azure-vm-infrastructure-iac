# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Networking (02_networking)
# 📂 Output Definitions (outputs.tf)
# 🎯 Exports ALL values downstream environments need to reference
#    this networking module (VNet ID, subnet IDs for compute module).
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🌐 Virtual Network ID
# 🎯 Full ARM resource ID of the created VNet
# 📌 Used by compute module to attach NICs to this network
# 📌 Format: /subscriptions/{sub}/resourceGroups/{rg}/providers/Microsoft.Network/virtualNetworks/{vnet}
# ──────────────────────────────────────────────────────────
output "virtual_network_id" {
  description = "ID of the created virtual network."
  value       = azurerm_virtual_network.landing_zone.id
}

# ──────────────────────────────────────────────────────────
# 📂 Subnet IDs Map
# 🎯 Map of subnet IDs keyed by subnet name (e.g., {"snet-backend": "/...", "snet-dmz": "/..."})
# 📌 Used by compute module to deploy VMs into specific subnets
# 📌 Key is the subnet name, Value is the full ARM resource ID
# ──────────────────────────────────────────────────────────
output "subnet_ids" {
  description = "Map of created subnet IDs by subnet name."
  value       = { for k, s in azurerm_subnet.subnet : k => s.id }
}
