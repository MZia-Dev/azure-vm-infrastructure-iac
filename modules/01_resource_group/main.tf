# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Resource Group (01_resource_group)
# 🎯 Creates a single Azure Resource Group for the environment.
#    This acts as the logical container for all other resources.
# ═══════════════════════════════════════════════════════════

resource "azurerm_resource_group" "landing_zone" {
  name     = var.name
  location = var.location
  tags     = var.tags
}
