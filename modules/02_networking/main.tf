# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Networking (02_networking)
# 🎯 Creates the Virtual Network (VNet) and Subnets for the
#    Azure landing zone. Optionally enables DDoS protection.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────────
# 🌐 Azure Virtual Network (VNet)
# 🎯 Creates the main network isolated per environment.
# 📌 Uses the `address_space` variable for CIDR blocks.
# 📌 Inherits tags from the caller (dev/prod).
# 📌 Conditionally enables DDoS protection if requested.
# ──────────────────────────────────────────────────────────────
resource "azurerm_virtual_network" "landing_zone" {
  name                = var.virtual_network_name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags

  dynamic "ddos_protection_plan" {
    for_each = var.ddos_protection_enabled ? [1] : []
    content {
      enable = true
      id     = ""
    }
  }
}

# ──────────────────────────────────────────────────────────────
# 📂 Azure Subnets (Dynamic/For-Each)
# 🎯 Creates multiple subnets within the VNet based on `var.subnets`.
# 📌 Each subnet gets a unique CIDR prefix and optional service endpoints.
# 📌 Supports delegations for Azure services (e.g., App Service, ACI).
# ──────────────────────────────────────────────────────────────
resource "azurerm_subnet" "subnet" {
  for_each = { for subnet in var.subnets : subnet.name => subnet }

  name                 = each.value.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.landing_zone.name
  address_prefixes     = [each.value.prefix]
  service_endpoints    = length(each.value.service_endpoints) > 0 ? each.value.service_endpoints : null

  dynamic "delegation" {
    for_each = length(each.value.delegations) > 0 ? each.value.delegations : []
    content {
      name = delegation.value
      service_delegation {
        name = delegation.value
      }
    }
  }
}
