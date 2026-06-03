# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Key Vault (04_key_vault)
# 📂 Input Variables
# 🎯 Defines all required input parameters for the Key Vault
#    module including authentication, configuration, and secrets.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🔐 Key Vault Name
# 🎯 Unique name for the Azure Key Vault instance. Must be
#    globally unique across all Azure tenants as it creates
#    a DNS entry (vault_name.vaultcore.azure.net).
# ──────────────────────────────────────────────────────────
variable "key_vault_name" {
  description = "The name of the Azure Key Vault. Must be globally unique."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 📂 Resource Group Reference
# 🎯 Name of the Azure Resource Group where the Key Vault
#    will be deployed.
# ──────────────────────────────────────────────────────────
variable "resource_group_name" {
  description = "The name of the resource group where the Key Vault will be created."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 📍 Deployment Location
# 🎯 Azure region where the Key Vault will be provisioned.
#    Should match the environment location for consistency.
# ──────────────────────────────────────────────────────────
variable "location" {
  description = "The Azure region where the Key Vault will be deployed."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🏢 Azure Tenant ID
# 🎯 The Azure Active Directory tenant ID used for authentication
#    and access control configuration.
# ──────────────────────────────────────────────────────────
variable "tenant_id" {
  description = "The Azure Active Directory tenant ID."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 👤 Service Principal Object ID
# 🎯 The object ID of the service principal or user that will
#    have access to the Key Vault. Used for access policy configuration.
# ──────────────────────────────────────────────────────────
variable "object_id" {
  description = "The object ID of the service principal or user for Key Vault access policies."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 💿 SKU Selection
# 🎯 Determines the Key Vault pricing tier. Standard provides
#    software-backed keys while Premium adds HSM-backed keys.
# ──────────────────────────────────────────────────────────
variable "sku_name" {
  description = "The SKU name for the Key Vault. Options: 'standard' or 'premium'."
  type        = string
  default     = "standard"
}

# ──────────────────────────────────────────────────────────
# 🌐 Allowed IP Ranges
# 🎯 Optional list of IPv4 addresses allowed to access the
#    Key Vault through network ACLs. Empty list allows all.
# ──────────────────────────────────────────────────────────
variable "allowed_ip_ranges" {
  description = "Optional list of IPv4 CIDR ranges allowed to access the Key Vault."
  type        = list(string)
  default     = []
}

# ──────────────────────────────────────────────────────────
# 🗝️ VM Password Secrets Map
# 🎯 Map of VM secret names to their password values. Each entry
#    creates a separate Key Vault secret. Keys should follow naming
#    convention like "<vm-name>-admin-password".
# ──────────────────────────────────────────────────────────
variable "vm_passwords" {
  description = "Map of VM admin passwords to store as Key Vault secrets. Keys are secret names, values are passwords."
  type        = map(string)
}

# ──────────────────────────────────────────────────────────
# 📅 Secret Expiration Date
# 🎯 ISO 8601 expiration date for all secrets stored in the
#    Key Vault. Format: "2025-12-31T23:59:59Z".
# ──────────────────────────────────────────────────────────
variable "secret_expiration_date" {
  description = "The expiration date for secrets in ISO 8601 format (e.g., '2025-12-31T23:59:59Z')."
  type        = string
  default     = "2030-12-31T23:59:59Z"
}