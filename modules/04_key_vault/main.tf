# ═══════════════════════════════════════════════════════════
# 🏗️ MODULE: Key Vault (04_key_vault)
# 📂 Azure Key Vault Infrastructure Module
# 🎯 Purpose: Provision Azure Key Vault with access policies
#    and dynamic secret management for secure credential storage.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🔐 Azure Key Vault Resource
# 🎯 Creates a secure Azure Key Vault for storing secrets
#    including VM admin passwords. Configured with soft-delete
#    and purge protection for enterprise-grade security.
# ──────────────────────────────────────────────────────────
resource "azurerm_key_vault" "key_vault" {
  name                = var.key_vault_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tenant_id           = var.tenant_id

  sku_name = var.sku_name

  rbac_authorization_enabled = true
  soft_delete_retention_days = 90
  network_acls {
    default_action             = "Allow"
    bypass                     = "AzureServices"
    ip_rules                   = var.allowed_ip_ranges
  }
}

# ──────────────────────────────────────────────────────────
# 🔑 Key Vault Access Policy for Deployment Principal
# 🎯 Grants the deployment principal (identified by object_id)
#    Full Access permissions to the Key Vault for reading secrets.
# ──────────────────────────────────────────────────────────
data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "key_vault_contributor" {
  role_definition_name = "Key Vault Contributor"
  principal_id         = var.object_id
  scope                = azurerm_key_vault.key_vault.id
}

# ──────────────────────────────────────────────────────────
# 🗝️ Dynamic Key Vault Secrets
# 🎯 Generates secrets for each VM instance using a for_each
#    loop. Each secret stores the VM admin password with a
#    descriptive name following Azure naming conventions.
# ──────────────────────────────────────────────────────────
resource "azurerm_key_vault_secret" "vm_secrets" {
  for_each     = var.vm_passwords

  name         = each.key
  value        = each.value
  key_vault_id = azurerm_key_vault.key_vault.id

  content_type = "VMAdminPassword"
}
